-- Vista previa de la grilla (Diseño): refleja las columnas elegidas y cabe en la ventana
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
local fit = ns.Config.GridPreviewFit
local max = fit(10, 36, 4)
local filled, fits = true, true
for cols = 1, 10 do
    for size = 24, 60, 4 do
        local n, k = fit(cols, size, 4)
        if n <= cols or n > max then filled = false end
        if k > 1 or (cols * (size + 4) - 4) * k > 236.01 then fits = false end
    end
end
check(filled, "siempre llena la primera fila y empieza la segunda")
check(fits, "siempre cabe en el ancho libre")
check(select(2, fit(5, 36, 4)) == 1, "5 columnas de 36 px: tamaño real")
check(select(2, fit(8, 36, 4)) < 1, "8 columnas de 36 px: se reduce")
print(ok_all and "GRIDPREVIEW OK" or "GRIDPREVIEW FAILED")
