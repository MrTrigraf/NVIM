-- ────────────────────────────────────────────────────────────────────
-- lua/plugins/explorer.lua
-- nvim-tree — файловое дерево в левом сплите.
-- ────────────────────────────────────────────────────────────────────

return {
  {
    "nvim-tree/nvim-tree.lua",
    lazy = false,

    keys = {
      {
        "<leader>e",
        function()
          require("nvim-tree.api").tree.toggle({ path = vim.uv.cwd() })
        end,
        desc = "Explorer (nvim-tree)",
      },
      {
        "<leader>E",
        function()
          local dir = vim.fn.expand("%:p:h")
          if dir == "" then
            dir = vim.uv.cwd()
          end
          require("nvim-tree.api").tree.toggle({ path = dir })
        end,
        desc = "Explorer (current file dir)",
      },
    },

    config = function()
      local api = require("nvim-tree.api")
      local tree_theme = require("util.nvim_tree_theme")
      tree_theme.setup_highlights()

      local function on_attach(bufnr)
        local function opts(desc)
          return {
            desc = "nvim-tree: " .. desc,
            buffer = bufnr,
            noremap = true,
            silent = true,
            nowait = true,
          }
        end

        -- Базовые маппинги nvim-tree: оставляем полезные дефолты
        -- (<C-k>, g?, - , <BS>, R, поиск и т.п.).
        api.map.on_attach.default(bufnr)

        -- Навигация: сохраняем привычные клавиши.
        vim.keymap.set("n", "l", api.node.open.edit, opts("Open"))
        vim.keymap.set("n", "h", api.node.navigate.parent_close, opts("Close directory"))
        vim.keymap.set("n", "<CR>", api.node.open.edit, opts("Open"))
        vim.keymap.set("n", "v", api.node.open.vertical, opts("Open: Vertical Split"))
        vim.keymap.set("n", "s", api.node.open.horizontal, opts("Open: Horizontal Split"))
        vim.keymap.set("n", "P", api.node.open.preview, opts("Preview"))
        vim.keymap.set("n", "H", api.filter.dotfiles.toggle, opts("Toggle hidden"))
        vim.keymap.set("n", "<", api.tree.change_root_to_parent, opts("Up"))
        vim.keymap.set("n", ".", api.tree.change_root_to_node, opts("Set root"))

        -- Файловые операции.
        vim.keymap.set("n", "a", api.fs.create, opts("Create file or directory"))
        vim.keymap.set("n", "A", api.fs.create, opts("Create directory (end with /)"))
        vim.keymap.set("n", "d", api.fs.remove, opts("Delete"))
        vim.keymap.set("n", "r", api.fs.rename, opts("Rename"))
        vim.keymap.set("n", "c", api.fs.copy.node, opts("Copy"))
        vim.keymap.set("n", "y", api.fs.copy.node, opts("Copy to clipboard"))
        vim.keymap.set("n", "x", api.fs.cut, opts("Cut"))
        vim.keymap.set("n", "p", api.fs.paste, opts("Paste"))
        vim.keymap.set("n", "m", api.fs.move, opts("Move"))
        vim.keymap.set("n", "Y", api.fs.copy.absolute_path, opts("Copy absolute path"))
        vim.keymap.set("n", "O", api.node.run.system, opts("Open with system app"))

        vim.keymap.set("n", "R", api.tree.reload, opts("Refresh"))
        vim.keymap.set("n", "q", api.tree.close, opts("Close"))
        vim.keymap.set("n", "<Esc>", api.tree.close, opts("Close"))
      end

      require("nvim-tree").setup({
        on_attach = on_attach,

        hijack_cursor = true,
        disable_netrw = true,
        hijack_netrw = true,
        hijack_directories = { enable = true, auto_open = true },
        update_focused_file = { enable = false },
        sync_root_with_cwd = false,

        view = {
          width = 28,
          side = "left",
          signcolumn = "no",
          cursorline = false,
        },

        renderer = {
          full_name = true,
          indent_width = 2,
          root_folder_label = ":~",
          indent_markers = { enable = true },
          decorators = {
            "Git",
            "Open",
            "Hidden",
            "Modified",
            "Bookmark",
            "Diagnostics",
            "Copied",
            tree_theme.Decorator,
            "Cut",
          },

          icons = {
            web_devicons = {
              file = { enable = true, color = true },
              folder = { enable = false, color = true },
            },
            show = {
              file = true,
              folder = true,
              folder_arrow = true,
              git = true,
              modified = true,
              hidden = false,
              diagnostics = true,
              bookmarks = true,
            },
            git_placement = "right_align",
            modified_placement = "right_align",
            diagnostics_placement = "right_align",
            glyphs = {
              folder = {
                arrow_closed = vim.fn.nr2char(0xf0142),
                arrow_open = vim.fn.nr2char(0xf0140),
                default = vim.fn.nr2char(0xe5ff),
                open = vim.fn.nr2char(0xe5fe),
                empty = vim.fn.nr2char(0xe5fd),
                empty_open = vim.fn.nr2char(0xe5fe),
              },
              git = {
                staged = "✓",
                unstaged = "~",
                unmerged = "",
                renamed = "➜",
                untracked = "★",
                deleted = "✖",
                ignored = "◌",
              },
            },
          },
        },

        modified = {
          enable = true,
          show_on_dirs = true,
          show_on_open_dirs = false,
        },

        diagnostics = {
          enable = true,
          show_on_dirs = true,
          show_on_open_dirs = false,
        },

        git = {
          enable = true,
          show_on_dirs = true,
          show_on_open_dirs = false,
        },

        filters = {
          dotfiles = false,
          git_ignored = false,
          custom = {
            "^\\.git$",
            "^node_modules$",
          },
        },

        actions = {
          use_system_clipboard = true,
          open_file = { quit_on_open = false },
        },
      })

      local pending_first_node = false

      api.events.subscribe(api.events.Event.TreeOpen, function()
        pending_first_node = true
      end)

      local function hide_empty_unnamed_buffers()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
            local name = vim.api.nvim_buf_get_name(buf)
            if name == "" and vim.bo[buf].filetype == "" and vim.bo[buf].buftype == "" and not vim.bo[buf].modified then
              vim.bo[buf].buflisted = false
            end
          end
        end
      end

      api.events.subscribe(api.events.Event.TreeRendered, function(payload)
        if pending_first_node then
          pending_first_node = false
          hide_empty_unnamed_buffers()
          local win = payload and payload.winnr
          if win and vim.api.nvim_win_is_valid(win) then
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.api.nvim_buf_line_count(buf) >= 2 then
              vim.api.nvim_win_call(win, function()
                vim.api.nvim_win_set_cursor(win, { 2, 0 })
                local line = vim.api.nvim_buf_get_lines(buf, 1, 2, false)[1]
                local node = api.tree.get_node_under_cursor()
                if line and node then
                  local col = vim.fn.stridx(line, node.name)
                  if col >= 0 then
                    vim.api.nvim_win_set_cursor(win, { 2, col })
                  end
                end
              end)
            end
          end
        end
      end)

      vim.api.nvim_create_autocmd("BufWritePost", {
        callback = function()
          vim.schedule(function()
            pcall(function()
              require("nvim-tree.api").git.reload()
            end)
          end)
        end,
      })

      vim.api.nvim_create_autocmd("TermClose", {
        pattern = "*lazygit",
        callback = function()
          pcall(function()
            require("nvim-tree.api").tree.reload()
          end)
        end,
      })

      vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
        pattern = "NvimTree*",
        callback = function(args)
          local buf = args.buf or vim.api.nvim_get_current_buf()
          if vim.bo[buf].filetype == "NvimTree" then
            vim.bo[buf].buflisted = false
            vim.wo.foldcolumn = "0"
          end
        end,
      })
    end,
  },
}
