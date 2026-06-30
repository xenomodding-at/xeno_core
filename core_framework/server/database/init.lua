-- Fuehrt das Schema beim Resource-Start aus, falls Tabellen fehlen.
-- Hinweis: Fuer Produktivbetrieb das schema.sql lieber einmalig manuell importieren.

CreateThread(function()
    local schemaPath = GetResourcePath(GetCurrentResourceName()) .. '/server/database/schema.sql'
    local f = io.open(schemaPath, 'r')
    if not f then
        print('^1[core_framework]^7 schema.sql nicht gefunden, ueberspringe Auto-Import.')
        return
    end
    local content = f:read('*a')
    f:close()

    for statement in content:gmatch('[^;]+;') do
        if statement:match('%S') then
            MySQL.query(statement, {})
        end
    end

    print('^2[core_framework]^7 Datenbankschema geprueft/initialisiert.')
end)
