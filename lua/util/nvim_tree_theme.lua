-- ────────────────────────────────────────────────────────────────────
-- lua/util/nvim_tree_theme.lua
-- Кастомные иконки папок и цвета имён файлов для nvim-tree.
-- Палитра взята из kanagawa-paper, как и в прежней конфигурации.
-- ────────────────────────────────────────────────────────────────────

local api = require("nvim-tree.api")

local function name_to_highlight(name, ext)
  local by_name = {
    ["Makefile"]            = "NvimTreeFileNameMakefile",
    ["makefile"]            = "NvimTreeFileNameMakefile",
    ["GNUmakefile"]         = "NvimTreeFileNameMakefile",
    ["Dockerfile"]          = "NvimTreeFileNameDocker",
    ["dockerfile"]          = "NvimTreeFileNameDocker",
    ["docker-compose.yml"]  = "NvimTreeFileNameDocker",
    ["docker-compose.yaml"] = "NvimTreeFileNameDocker",
    ["go.mod"]              = "NvimTreeFileNameDim",
    ["go.sum"]              = "NvimTreeFileNameDim",
    [".gitignore"]          = "NvimTreeFileNameDim",
    [".gitattributes"]      = "NvimTreeFileNameDim",
    [".env"]                = "NvimTreeFileNameDim",
    [".editorconfig"]       = "NvimTreeFileNameDim",
  }
  if by_name[name] then return by_name[name] end

  local by_ext = {
    go    = "NvimTreeFileNameGo",
    lua   = "NvimTreeFileNameLua",
    yml   = "NvimTreeFileNameYaml",
    yaml  = "NvimTreeFileNameYaml",
    json  = "NvimTreeFileNameJson",
    toml  = "NvimTreeFileNameToml",
    sh    = "NvimTreeFileNameShell",
    bash  = "NvimTreeFileNameShell",
    fish  = "NvimTreeFileNameShell",
    zsh   = "NvimTreeFileNameShell",
  }
  return by_ext[ext]
end

local folder_icons = {
  -- Точки входа и оркестрация
  cmd                = { 0xf120,  "NvimTreeFolderCmd"    },  -- springBlue
  main               = { 0xf135,  "NvimTreeFolderMain"   },  -- dragonYellow
  bin                = { 0xf471,  "NvimTreeFolderBin"    },  -- dragonAqua

  -- Конфигурация
  config             = { 0xe615,  "NvimTreeFolderConfig" },  -- dragonAqua
  configs            = { 0xe615,  "NvimTreeFolderConfig" },
  settings           = { 0xe615,  "NvimTreeFolderConfig" },
  env                = { 0xf462,  "NvimTreeFolderEnv"    },  -- dragonAqua

  -- Исходный код
  src                = { 0xf121,  "NvimTreeFolderSrc"    },  -- crystalBlue
  lib                = { 0xf121,  "NvimTreeFolderSrc"    },
  internal           = { 0xf07b,  "NvimTreeFolderInternal" },  -- crystalBlue

  -- Пакеты и сборка
  pkg                = { 0xf487,  "NvimTreeFolderPkg"    },  -- dragonGreen
  dist               = { 0xf471,  "NvimTreeFolderPkg"    },
  build              = { 0xf471,  "NvimTreeFolderPkg"    },

  -- Ядро / важное
  core               = { 0xf2db,  "NvimTreeFolderCore"   },  -- dragonRed

  -- Архитектурные слои
  usecase            = { 0xf085,  "NvimTreeFolderUsecase" },  -- dragonYellow
  usecases           = { 0xf085,  "NvimTreeFolderUsecase" },
  service            = { 0xf013,  "NvimTreeFolderService" },  -- dragonAqua
  services           = { 0xf013,  "NvimTreeFolderService" },
  repository         = { 0xf1c0,  "NvimTreeFolderRepo"   },  -- dragonYellow
  repositories       = { 0xf1c0,  "NvimTreeFolderRepo"   },
  infrastructure     = { 0xf233,  "NvimTreeFolderInfra"  },  -- dragonYellow

  -- HTTP / API
  api                = { 0xf462,  "NvimTreeFolderApi"    },  -- springBlue
  client             = { 0xf109,  "NvimTreeFolderApi"    },
  server             = { 0xf233,  "NvimTreeFolderApi"    },
  router             = { 0xf126,  "NvimTreeFolderRouter" },  -- dragonViolet
  routes             = { 0xf126,  "NvimTreeFolderRouter" },
  http               = { 0xf07b,  "NvimTreeFolderHttp"   },  -- springBlue
  grpc               = { 0xf07b,  "NvimTreeFolderHttp"   },

  -- Данные
  db                 = { 0xf1c0,  "NvimTreeFolderDb"     },  -- crystalBlue
  database           = { 0xf1c0,  "NvimTreeFolderDb"     },
  migrations         = { 0xf021,  "NvimTreeFolderMigration" },  -- crystalBlue
  migration          = { 0xf021,  "NvimTreeFolderMigration" },

  -- Тесты
  tests              = { 0xf188,  "NvimTreeFolderTest"    },  -- autumnYellow
  test               = { 0xf188,  "NvimTreeFolderTest"    },
  __tests__          = { 0xf188,  "NvimTreeFolderTest"    },
  mocks              = { 0xf12e,  "NvimTreeFolderMock"    },  -- dragonViolet
  mock               = { 0xf12e,  "NvimTreeFolderMock"    },
  fixtures           = { 0xf12e,  "NvimTreeFolderFixture" },  -- dragonViolet
  e2e                = { 0xf188,  "NvimTreeFolderE2e"     },  -- dragonRed

  -- Утилиты
  utils              = { 0xf0ad,  "NvimTreeFolderUtils"   },  -- boatYellow2
  util               = { 0xf0ad,  "NvimTreeFolderUtils"   },
  helpers            = { 0xf0ad,  "NvimTreeFolderUtils"   },
  helper             = { 0xf0ad,  "NvimTreeFolderUtils"   },
  common             = { 0xf0ad,  "NvimTreeFolderUtils"   },
  shared             = { 0xf0ad,  "NvimTreeFolderUtils"   },
  tools              = { 0xf0ad,  "NvimTreeFolderUtils"   },

  -- Стили / ассеты
  styles             = { 0xe749,  "NvimTreeFolderStyles"  },  -- sakuraPink
  css                = { 0xe749,  "NvimTreeFolderStyles"  },
  assets             = { 0xf03e,  "NvimTreeFolderAssets"  },  -- dragonViolet
  images             = { 0xf03e,  "NvimTreeFolderAssets"  },
  img                = { 0xf03e,  "NvimTreeFolderAssets"  },
  icons              = { 0xf03e,  "NvimTreeFolderAssets"  },
  fonts              = { 0xf031,  "NvimTreeFolderAssets"  },
  static             = { 0xf6ff,  "NvimTreeFolderStatic"  },  -- dragonYellow
  scripts            = { 0xf121,  "NvimTreeFolderScripts" },  -- dragonYellow

  -- DevOps
  docker             = { 0xf308,  "NvimTreeFolderDocker"  },  -- dragonBlue
  ["docker-compose"] = { 0xf308,  "NvimTreeFolderDocker"  },
  k8s                = { 0xf10b,  "NvimTreeFolderK8s"     },  -- springBlue
  kubernetes         = { 0xf10b,  "NvimTreeFolderK8s"     },
  terraform          = { 0xe69d,  "NvimTreeFolderTerraform" },  -- dragonViolet
  ansible            = { 0xf434,  "NvimTreeFolderAnsible" },  -- dragonRed

  -- Системные
  [".git"]         = { 0xe5fb, "NvimTreeFolderGit"     },  -- dragonOrange
  [".github"]      = { 0xe5fd, "NvimTreeFolderGitHub"  },  -- dragonViolet
  [".gitlab"]      = { 0xf296, "NvimTreeFolderGitLab"  },  -- dragonOrange
  [".vscode"]      = { 0xe70c, "NvimTreeFolderVscode"  },  -- springBlue
  [".idea"]        = { 0xe7b5, "NvimTreeFolderIdea"    },  -- dragonRed
  ["node_modules"] = { 0xe5fa, "NvimTreeFolderNodeModules" },  -- dragonRed
  vendor           = { 0xe5fa, "NvimTreeFolderVendor"  },  -- dragonOrange
  target           = { 0xf471, "NvimTreeFolderTarget"  },  -- dragonRed
}

local folder_colors = {
  ["NvimTreeFolderCmd"]        = "#7FB4CA", -- springBlue
  ["NvimTreeFolderMain"]       = "#C4B28A", -- dragonYellow
  ["NvimTreeFolderBin"]        = "#8EA49E", -- dragonAqua
  ["NvimTreeFolderConfig"]     = "#8EA49E", -- dragonAqua
  ["NvimTreeFolderEnv"]        = "#8EA49E",
  ["NvimTreeFolderSrc"]        = "#7E9CD8", -- crystalBlue
  ["NvimTreeFolderInternal"]   = "#7E9CD8",
  ["NvimTreeFolderPkg"]        = "#699469", -- dragonGreen
  ["NvimTreeFolderCore"]       = "#C4746E", -- dragonRed
  ["NvimTreeFolderUsecase"]    = "#C4B28A", -- dragonYellow
  ["NvimTreeFolderService"]    = "#8EA49E",
  ["NvimTreeFolderRepo"]       = "#C4B28A",
  ["NvimTreeFolderInfra"]      = "#C4B28A",
  ["NvimTreeFolderApi"]        = "#7FB4CA",
  ["NvimTreeFolderRouter"]     = "#8992A7", -- dragonViolet
  ["NvimTreeFolderHttp"]       = "#7FB4CA",
  ["NvimTreeFolderDb"]         = "#7E9CD8",
  ["NvimTreeFolderMigration"]  = "#7E9CD8",
  ["NvimTreeFolderTest"]       = "#DCA561", -- autumnYellow
  ["NvimTreeFolderMock"]       = "#8992A7",
  ["NvimTreeFolderFixture"]    = "#8992A7",
  ["NvimTreeFolderE2e"]        = "#C4746E",
  ["NvimTreeFolderUtils"]      = "#C0A36E", -- boatYellow2
  ["NvimTreeFolderStyles"]     = "#D27E99", -- sakuraPink
  ["NvimTreeFolderAssets"]     = "#8992A7",
  ["NvimTreeFolderStatic"]     = "#C4B28A",
  ["NvimTreeFolderScripts"]    = "#C4B28A",
  ["NvimTreeFolderDocker"]     = "#658594", -- dragonBlue
  ["NvimTreeFolderK8s"]        = "#7FB4CA",
  ["NvimTreeFolderTerraform"]  = "#8992A7",
  ["NvimTreeFolderAnsible"]    = "#C4746E",
  ["NvimTreeFolderGit"]        = "#B6927B", -- dragonOrange
  ["NvimTreeFolderGitHub"]     = "#8992A7",
  ["NvimTreeFolderGitLab"]     = "#B6927B",
  ["NvimTreeFolderVscode"]     = "#7FB4CA",
  ["NvimTreeFolderIdea"]       = "#C4746E",
  ["NvimTreeFolderNodeModules"]= "#C4746E",
  ["NvimTreeFolderVendor"]     = "#B6927B",
  ["NvimTreeFolderTarget"]     = "#C4746E",
}

local file_colors = {
  ["NvimTreeFileNameGo"]       = "#7FB4CA", -- crystalBlue   (.go)
  ["NvimTreeFileNameLua"]      = "#8992A7", -- dragonViolet  (.lua)
  ["NvimTreeFileNameYaml"]     = "#C4B28A", -- dragonYellow  (.yml/.yaml)
  ["NvimTreeFileNameJson"]     = "#C0A36E", -- boatYellow2   (.json)
  ["NvimTreeFileNameToml"]     = "#DCA561", -- autumnYellow  (.toml)
  ["NvimTreeFileNameShell"]    = "#699469", -- dragonGreen   (.sh/.bash/.fish/.zsh)
  ["NvimTreeFileNameDocker"]   = "#658594", -- dragonBlue    (Dockerfile, docker-compose)
  ["NvimTreeFileNameMakefile"] = "#B6927B", -- dragonOrange  (Makefile)
  ["NvimTreeFileNameDim"]      = "#727169", -- fujiGray      (go.mod, .gitignore, .env)
}

local M = {}

function M.setup_highlights()
  for group, color in pairs(folder_colors) do
    vim.api.nvim_set_hl(0, group, { fg = color, default = true })
  end

  for group, color in pairs(file_colors) do
    vim.api.nvim_set_hl(0, group, { fg = color, default = true })
  end
end

local ThemeDecorator = api.Decorator:extend()

function ThemeDecorator:new()
  self.enabled         = true
  self.highlight_range = "name"
  self.icon_placement  = "none"
end

function ThemeDecorator:icon_node(node)
  if node.type ~= "directory" then
    return nil
  end

  local custom = folder_icons[node.name:lower()]
  if not custom then
    return nil
  end

  return {
    str = vim.fn.nr2char(custom[1]),
    hl  = { custom[2] },
  }
end

function ThemeDecorator:highlight_group(node)
  if node.type == "file" or node.type == "link" then
    return name_to_highlight(node.name, node.extension)
  end
  return nil
end

M.Decorator = ThemeDecorator

return M
