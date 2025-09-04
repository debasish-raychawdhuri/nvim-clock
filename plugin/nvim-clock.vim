if exists('g:loaded_nvim_clock')
  finish
endif
let g:loaded_nvim_clock = 1

" Define key mappings (optional)
nnoremap <silent> <leader>ct :ClockToggle<CR>
