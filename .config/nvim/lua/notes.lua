-- nb glue for the <leader>o keymaps in plugins/notes.lua.
local M = {}

M.dir = vim.fn.expand(vim.env.NB_DIR or "~/.nb") .. "/home"

-- Snippet extension: the file's, else the filetype (scratch buffers), else txt.
function M.ext()
  local ext = vim.fn.expand("%:e")
  if ext ~= "" then return ext end
  if vim.bo.filetype ~= "" then return vim.bo.filetype end
  return "txt"
end

local function nb(args, stdin)
  local res = vim.system(vim.list_extend({ "nb" }, args), { stdin = stdin or "", text = true }):wait()
  local msg = vim.trim((res.code == 0 and res.stdout or res.stderr):gsub("\27%[[%d;?]*%a", ""))
  vim.notify(msg, res.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR, { title = "nb" })
end

function M.save(lines, name, ext)
  nb({ "add", name .. "." .. ext }, table.concat(lines, "\n") .. "\n")
end

function M.note(text)
  -- --content: nb reads a lone argument such as "v1.2" as a filename.
  nb({ "add", "--content", text })
end

-- Asks for a name (blank: a timestamp), then saves the lines as a snippet.
function M.save_prompt(lines)
  local ext = M.ext()
  Snacks.input({ prompt = "Snippet name (." .. ext .. ", blank for timestamp)" }, function(name)
    if name == nil then return end
    M.save(lines, name ~= "" and name or os.date("%Y%m%d%H%M%S"), ext)
  end)
end

function M.note_prompt()
  Snacks.input({ prompt = "Quick note" }, function(text)
    if text and text ~= "" then M.note(text) end
  end)
end

-- Snippet picker: enter pastes the snippet below the cursor, alt-e opens it.
function M.pick()
  Snacks.picker.files({
    title = "Snippets",
    cwd = M.dir,
    exclude = { "*.md" },
    confirm = function(picker, item)
      picker:close()
      if item then
        vim.api.nvim_put(vim.fn.readfile(Snacks.picker.util.path(item)), "l", true, true)
      end
    end,
    win = { input = { keys = { ["<a-e>"] = { "edit", mode = { "n", "i" } } } } },
  })
end

return M
