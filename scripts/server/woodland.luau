landscape.alignToGround("tuft")
landscape.alignToGround("scree")
landscape.alignToGround("bilberry")
landscape.alignToGround("outcrop")

local pine = {collider = {radius = 0.29, height = 6.6}}
local rock = {collider = {radius = 1.09, height = 1.4}}

-- Each stand has a broken edge facing the trail and taller trees behind it.
local function stand(x, z, yaw, scale)
    local c, s = math.cos(yaw), math.sin(yaw)
    local function place(model, dx, dz, size, turn, shape)
        landscape.place(model, x + scale * (dx * c + dz * s), 0,
            z + scale * (dz * c - dx * s), yaw + turn, size * scale, shape)
    end
    place("pine", -3.7, -1.7, 0.89, 0.7, pine)
    place("pine", 1.2, -3.2, 1.18, 2.1, pine)
    place("pine", 3.7, 0.9, 0.76, 1.4, pine)
    place("pine", -1.4, 0.7, 1.02, 0.3, pine)
    place("outcrop", 0.8, 2.7, 0.91, 1.7, rock)
    place("bilberry", -0.9, 3.2, 1.3, 0.7)
    place("bilberry", 2.3, 2.1, 1.1, 2.2)
end

for _, site in ipairs({
    {-31, -39, 1.2, 1.18}, {34, -37, -1.1, 1.02},
    {-52, -25, 0.3, 0.87}, {55, -16, 0.6, 1.13},
    {-64, -6, -0.8, 1.07}, {72, -34, 1.6, 0.91},
    {-28, 24, -1.7, 1.16}, {29, 27, 1.9, 1.25},
    {-66, 34, 2.4, 1.1}, {68, 32, -1.8, 0.91},
    {-29, 63, 1.1, 1.21}, {31, 62, -2.2, 1.07},
    {-52, 72, 2.6, 0.82}, {54, 77, -0.2, 1.16},
    {-36, -71, -0.7, 0.92}, {29, -67, 2.3, 1.24},
    {-13, -58, 1.4, 0.83}, {15, -48, -0.9, 1.05},
    {-14, 37, 2.4, 0.81}, {14, 54, -1.2, 0.95},
    {-46, 2, 1.4, 0.98}, {51, 1, -1.5, 0.91},
    {-7, 96, 0.28, 1.3}, {8, 96, -0.9, 1.14},
    {-23, 109, 1.27, 1.23}, {23, 115, -1.5, 1.1},
    {-25, 132, 2.4, 1.1}, {24, 134, -1.5, 1.16},
    {64, 99, -1.1, 1.27}, {83, 96, 0.4, 1.45},
    {103, 97, -0.9, 1.32}, {119, 114, -1.5, 1.1},
}) do
    stand(site[1], site[2], site[3], site[4])
end

-- Keep the outer woods irregular without consuming the combat random stream.
for i = -5, 5 do
    local offset = i * 24
    stand(offset, -99 + 9 * math.sin(i * 5.6), i * 0.64, 1.4)
    stand(-110 + 12 * math.cos(i * 1.7), offset, i * 0.92, 1.56)
    if i < 4 then
        stand(107 + 9 * math.sin(i * 1.3), offset, i * 1.3, 1.45)
    end
end
