--
-- StickLookCameraRegister
--
-- Fuegt die StickLookCamera-Spezialisierung automatisch jedem betretbaren
-- Fahrzeugtyp hinzu (Traktoren, Erntemaschinen, LKW, Autos usw.).
--

local modName = g_currentModName

local function addStickLookCameraSpec(typeManager)
    if typeManager.typeName ~= "vehicle" then
        return
    end

    for typeName, typeEntry in pairs(typeManager:getTypes()) do
        if typeEntry ~= nil and SpecializationUtil.hasSpecialization(Enterable, typeEntry.specializations) then
            typeManager:addSpecialization(typeName, modName .. ".stickLookCamera")
        end
    end
end

-- vor der Validierung der Typen ausfuehren, damit die Spezialisierung sicher greift
TypeManager.validateTypes = Utils.prependedFunction(TypeManager.validateTypes, addStickLookCameraSpec)
