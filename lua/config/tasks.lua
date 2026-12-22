-- Lightweight async build/test task runner with live output split + Quickfix error parsing

local M = {}

local state = {
  job_id = nil,
  buf = nil,
  win = nil,
}

local function ensure_output_window(title)
  if not state.buf or not vim.api.nvim_buf_is_valid(state.buf) then
    state.buf = vim.api.nvim_create_buf(false, true)
    vim.bo[state.buf].buftype = "nofile"
    vim.bo[state.buf].bufhidden = "hide"
    vim.bo[state.buf].swapfile = false
    vim.bo[state.buf].filetype = "task-output"
  end

  vim.bo[state.buf].modifiable = true
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, { "=== " .. title .. " ===", "" })

  if not state.win or not vim.api.nvim_win_is_valid(state.win) then
    vim.cmd("botright 14split")
    state.win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(state.win, state.buf)
    vim.wo[state.win].number = false
    vim.wo[state.win].relativenumber = false
    vim.wo[state.win].wrap = false
  end
end

local function append_lines(lines)
  if not state.buf or not vim.api.nvim_buf_is_valid(state.buf) then
    return
  end
  local cleaned = {}
  for _, line in ipairs(lines) do
    local s = line:gsub("\r$", "")
    if s ~= "" then
      table.insert(cleaned, s)
    end
  end
  if #cleaned == 0 then
    return
  end
  vim.bo[state.buf].modifiable = true
  local last = vim.api.nvim_buf_line_count(state.buf)
  vim.api.nvim_buf_set_lines(state.buf, last, last, false, cleaned)
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    local new_last = vim.api.nvim_buf_line_count(state.buf)
    pcall(vim.api.nvim_win_set_cursor, state.win, { new_last, 0 })
  end
end

function M.stop()
  if state.job_id then
    pcall(vim.fn.jobstop, state.job_id)
    state.job_id = nil
    vim.notify("Stopped running task", vim.log.levels.WARN)
  end
end

--- Run a command asynchronously, streaming output and populating Quickfix on completion.
---@param opts { title: string, cmd: string|string[], cwd?: string, efm?: string }
function M.run(opts)
  if state.job_id then
    vim.notify("A task is already running. Use :TaskStop or wait for it to finish.", vim.log.levels.WARN)
    return
  end

  vim.cmd("silent! wall")
  ensure_output_window(opts.title)

  local all_lines = {}
  local on_output = function(_, data)
    if not data then
      return
    end
    for _, line in ipairs(data) do
      local s = line:gsub("\r$", "")
      if s ~= "" then
        table.insert(all_lines, s)
      end
    end
    vim.schedule(function()
      append_lines(data)
    end)
  end

  state.job_id = vim.fn.jobstart(opts.cmd, {
    cwd = opts.cwd,
    stdout_buffered = false,
    stderr_buffered = false,
    on_stdout = on_output,
    on_stderr = on_output,
    on_exit = function(_, code)
      state.job_id = nil
      vim.schedule(function()
        append_lines({ "", string.format("=== Finished (exit code: %d) ===", code) })
        if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
          vim.bo[state.buf].modifiable = false
        end

        -- Populate Quickfix list with compiler/test errors
        local efm = opts.efm
          or table.concat({
            "%f:%l:%c: %trror: %m",
            "%f:%l:%c: %tarning: %m",
            "%f:%l: %trror: %m",
            "%f:%l: %tarning: %m",
            "%f:%l:%m",
          }, ",")

        local prev_cwd = vim.fn.getcwd()
        if opts.cwd and vim.fn.isdirectory(opts.cwd) == 1 then
          vim.cmd.lcd(vim.fn.fnameescape(opts.cwd))
        end
        vim.fn.setqflist({}, " ", {
          title = opts.title,
          lines = all_lines,
          efm = efm,
        })
        if opts.cwd then
          vim.cmd.lcd(vim.fn.fnameescape(prev_cwd))
        end

        local qf_items = vim.fn.getqflist()
        if code == 0 then
          vim.notify("Task succeeded: " .. opts.title, vim.log.levels.INFO)
        else
          vim.notify(
            string.format("Task failed (%d): %s (%d quickfix items)", code, opts.title, #qf_items),
            vim.log.levels.ERROR
          )
          if #qf_items > 0 then
            vim.cmd("botright copen 8")
          end
        end
      end)
    end,
  })

  if state.job_id <= 0 then
    state.job_id = nil
    vim.notify("Failed to start task: " .. opts.title, vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_user_command("TaskStop", M.stop, { desc = "Stop current running task" })

return M
