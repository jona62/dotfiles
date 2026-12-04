-- Render markdown in the buffer, and tick checkboxes with <leader>x.
vim.pack.add { 'https://github.com/MeanderingProgrammer/render-markdown.nvim' }

-- The default icons need a Nerd Font; without one they show as empty boxes.
require('render-markdown').setup(vim.g.have_nerd_font and {} or {
  heading = { icons = {} },
  checkbox = { unchecked = { icon = '☐ ' }, checked = { icon = '☑ ' } },
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function(args)
    vim.keymap.set('n', '<leader>x', function()
      local line = vim.api.nvim_get_current_line()
      local head, mark, tail = line:match '^(%s*[-*+%d.)]+%s+%[)([ xX])(%].*)$'
      if head then vim.api.nvim_set_current_line(head .. (mark == ' ' and 'x' or ' ') .. tail) end
    end, { buffer = args.buf, desc = 'Toggle checkbox' })
  end,
})
