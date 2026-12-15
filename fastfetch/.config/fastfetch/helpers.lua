local ESC = "\27["
function col(code, s) return ESC .. code .. "m" .. s .. ESC .. "0m" end

local function strip_ansi(s)
    return (tostring(s or ""):gsub("\27%[[0-9;]*m", ""))
end

local function visible_len(s)
    local v = strip_ansi(s)
    return select(2, v:gsub("[^\128-\191]", ""))
end

local function fit(s, width)
    s = tostring(s or "")
    local vis = visible_len(s)
    if vis > width then
        local out, n, i = {}, 0, 1
        while i <= #s and n < width - 1 do
            local esc = s:match("^\27%[[0-9;]*m", i)
            if esc then
                out[#out + 1] = esc
                i = i + #esc
            else
                local ch = s:match("^[\1-\127\194-\244][\128-\191]*", i) or s:sub(i, i)
                out[#out + 1] = ch
                n = n + 1
                i = i + #ch
            end
        end
        return table.concat(out) .. "…" .. ESC .. "0m" .. string.rep(" ", math.max(0, width - n - 1))
    end
    return s .. string.rep(" ", math.max(0, width - vis))
end

function ff_top(title, width)
    return col("90", "╭─ " .. col("95", title) .. " " .. col("90", string.rep("─", math.max(0, width - #title - 3)) .. "╮"))
end

function ff_bot(width)
    return col("90", "╰" .. string.rep("─", width) .. "╯")
end

function ff_row(icon, value, width)
    return col("90", "│") .. " " .. col("36", icon) .. " " .. col("39", fit(value, width)) .. col("90", " │")
end

local function pct(s) return tonumber(strip_ansi(s):match("%d+") or "0") end

local UNITS = { B = 1 / 1024 ^ 3, KiB = 1 / 1024 ^ 2, MiB = 1 / 1024, GiB = 1, TiB = 1024 }
local function gb(s)
    local n, unit = strip_ansi(s):match("([%d.]+)%s*(%a+)")
    if not n then n = strip_ansi(s):match("[%d.]+") end
    return (tonumber(n) or 0) * (UNITS[unit or ""] or 1)
end

function ff_bar(icon, text, percentage, text_width, bar_width)
    local n = math.max(0, math.min(bar_width, math.floor(pct(percentage) * bar_width / 100 + 0.5)))
    local bar = col("36", string.rep("━", n)) .. col("90", string.rep("─", bar_width - n))
    return col("90", "│") .. " " .. col("36", icon) .. " " .. bar .. " " .. col("39", fit(text, text_width)) .. col("90", " │")
end

function ff_mem(used, total, p)
    return ff_bar("󰍛", string.format("%.1f", gb(used)) .. col("90", string.format("/%.1fG", gb(total))), p, 10, 10)
end

function ff_disk(used, total, p)
    return ff_bar("󰋊", string.format("%.0f", gb(used)) .. col("90", string.format("/%.0fG", gb(total))), p, 10, 10)
end

function ff_cpu(name)
    local m = tostring(name or ""):match("i%d%-%d+[A-Za-z]*")
    if m then return m end
    m = tostring(name or ""):match("Ryzen%s+%d+%s+[%w%-]+")
    if m then return m end
    local s = tostring(name or "")
        :gsub("%(R%)", ""):gsub("%(TM%)", ""):gsub("CPU @.*", "")
        :gsub("Intel", ""):gsub("Core", ""):gsub("AMD", "")
        :gsub("%s+", " ")
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

function fit_ansi(s, width) return fit(s, width) end

function ff_time(value, width)
    return col("90", "│") .. " " .. fit(value, width) .. col("90", " │")
end

function ff_dots()
    local d = {
        col("91", "⬤"), col("93", "⬤"), col("92", "⬤"), col("94", "⬤"),
        col("95", "⬤"), col("96", "⬤"), col("97", "⬤"), col("90", "⬤"),
    }
    return table.concat(d, " ")
end
