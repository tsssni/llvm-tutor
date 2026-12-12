vim.lsp.enable('clice')
vim.lsp.enable('cmake')
if vim.env.NVIM_TREESITTERS then
  for path in vim.gsplit(vim.env.NVIM_TREESITTERS, ':', { plain = true, trimempty = true }) do
    vim.opt.runtimepath:append(path)
  end
end
