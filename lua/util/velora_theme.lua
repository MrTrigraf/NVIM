-- ============================================================================
-- lua/util/velora_theme.lua
-- Чтение цветовой схемы Velora для Neovim.
--
-- Источник — `velora/themes/current/nvim.lua` из репозитория Hyprland.
-- `themes/current` — симлинк на активную тему, поэтому nvim получает
-- палитру текущей темы без генераторов и перезапуска Hyprland.
--
-- Смена темы применяется на лету: модуль следит за папкой тем и за файлом
-- палитры активной темы. Подписчик (colorscheme.lua) перекрашивает редактор.
-- ============================================================================

local M = {}

-- Путь к файлу темы. Абсолютный, потому что папка оболочки лежит вне
-- конфига nvim.
local THEMES_DIR = "~/.config/hypr/velora/themes"
local CURRENT_LINK = THEMES_DIR .. "/current"

local cached = nil

-- Состояние слежения и подписка на смену темы.
local callback = nil
local last_signature = nil
local last_palette = nil
local handles = {}
local check_pending = false

-- Отпечаток активной темы: цель симлинка и время правки файла палитры.
local function signature()
  local dir = vim.fn.expand(THEMES_DIR)
  local target = vim.uv.fs_realpath(vim.fn.expand(CURRENT_LINK))
  local result = { target = target, mtime = 0 }

  if not target then
    return result
  end

  local stat = vim.uv.fs_stat(target .. "/nvim.lua")

  if stat then
    result.mtime = stat.mtime.sec * 1000000000 + stat.mtime.nsec
  end

  -- Цель сравнивается без пути папки тем: интересует только имя темы.
  result.target = vim.fs.basename(target)

  return result
end

-- Читает файл темы целиком и кэширует результат.
-- При ошибке возвращает пустую таблицу: плагин kanagawa-paper останется
-- на своей палитре по умолчанию.
function M.load()
  if cached then
    return cached
  end

  local path = vim.fn.expand(CURRENT_LINK .. "/nvim.lua")

  -- Тема может не иметь файла для nvim. Это не ошибка: плагин останется
  -- на своей палитре по умолчанию.
  if vim.uv.fs_stat(path) == nil then
    cached = {}
    return cached
  end

  local chunk, err = loadfile(path)

  if not chunk then
    vim.notify("Velora: не удалось прочитать " .. path .. ": " .. tostring(err), vim.log.levels.WARN)
    cached = {}
    return cached
  end

  local ok, data = pcall(chunk)

  if not ok or type(data) ~= "table" then
    vim.notify("Velora: ошибка в " .. path, vim.log.levels.WARN)
    cached = {}
    return cached
  end

  cached = data
  return cached
end

-- Палитра темы. Пустая таблица означает «использовать значения плагина».
function M.palette()
  return M.load().palette or {}
end

-- Переопределения semantic-групп темы (необязательный раздел `theme`).
function M.theme()
  return M.load().theme or {}
end

-- Сброс кэша. Нужен при ручной смене темы без перезапуска nvim.
function M.reset()
  cached = nil
end

-- Сверяет отпечаток темы. При изменении сбрасывает кэш и вызывает
-- подписчика, если палитра действительно другая.
local function check()
  check_pending = false

  local sig = signature()

  if last_signature and sig.target == last_signature.target and sig.mtime == last_signature.mtime then
    return
  end

  last_signature = sig
  M.reset()

  local palette = M.palette()

  if vim.deep_equal(palette, last_palette) then
    return
  end

  last_palette = palette

  if not callback then
    return
  end

  local ok, err = pcall(callback)

  if not ok then
    vim.notify("Velora: не удалось применить тему: " .. tostring(err), vim.log.levels.WARN)
  end
end

-- Откладывает проверку, чтобы пачка событий файловой системы
-- отработала одним применением темы.
local function schedule_check()
  if check_pending then
    return
  end

  check_pending = true
  vim.defer_fn(check, 120)
end

-- Запускает слежение. Повторный вызов заменяет подписчика, но не плодит
-- наблюдателей.
function M.subscribe(fn)
  callback = fn

  if last_signature == nil then
    last_signature = signature()
    last_palette = M.palette()
  end

  if #handles > 0 then
    return
  end

  -- События папки тем: замена симлинка `current` и правка файлов темы.
  local dir_watcher = vim.uv.new_fs_event()

  if dir_watcher then
    local started = dir_watcher:start(vim.fn.expand(THEMES_DIR), {}, function()
      schedule_check()
    end)

    if started then
      handles[#handles + 1] = dir_watcher
    else
      dir_watcher:close()
    end
  end

  -- Страховка на случай пропущенных событий: симлинк и время правки
  -- файла палитры сравниваются раз в секунду.
  local timer = vim.uv.new_timer()

  if timer then
    timer:start(1000, 1000, function()
      vim.schedule(check)
    end)
    handles[#handles + 1] = timer
  end
end

return M
