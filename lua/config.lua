-- Runtime configuration loader for Gromacs.
--
-- Reads settings from %LOCALAPPDATA%/Gromacs/config.lua as a table
-- literal. Returns compiled defaults on any I/O or parse failure.

local M = {}

M.CONFIG_DIR     = "Gromacs"
M.CONFIG_FILE    = "config.lua"
M.SCHEMA_VERSION = 5

M.defaults = {
    auto_update    = true,
    telemetry      = false,
    ui_scale       = 1.0,
    log_level      = "warn",
    max_log_bytes  = 4194304,
    update_channel = "stable",
}

local function config_path()
    local base = os.getenv("LOCALAPPDATA") or os.getenv("HOME") or "."
    return base .. "\\" .. M.CONFIG_DIR .. "\\" .. M.CONFIG_FILE
end

M.config_path = config_path

function M.load()
    local f = io.open(config_path(), "r")
    if not f then return M.defaults end
    local body = f:read("*a")
    f:close()
    local chunk, err = load("return " .. body, "config", "t", {})
    if not chunk then return M.defaults end
    local ok, data = pcall(chunk)
    if not ok or type(data) ~= "table" then return M.defaults end
    local out = {}
    for k, v in pairs(M.defaults) do
        out[k] = (data[k] ~= nil) and data[k] or v
    end
    return out
end

function M.save(settings)
    local f = assert(io.open(config_path(), "w"))
    f:write("{\n")
    for k, v in pairs(settings) do
        if type(v) == "string" then
            f:write(string.format("  %s = %q,\n", k, v))
        else
            f:write(string.format("  %s = %s,\n", k, tostring(v)))
        end
    end
    f:write("}\n")
    f:close()
end

return M
