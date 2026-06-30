Core = Core or {}
Core.Version = '0.1.0'

function GetVectorDistance(p1, p2)
    return #(p1 - p2)
end

function RoundNumber(num, dec)
    dec = dec or 0
    local mult = 10 ^ dec
    return math.floor(num * mult + 0.5) / mult
end

function table.contains(tbl, val)
    for _, v in pairs(tbl) do
        if v == val then return true end
    end
    return false
end
