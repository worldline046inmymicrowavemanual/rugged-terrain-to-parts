local CENTER = Vector3.new(0, 20, 0) -- Terrain Editor Position X, Y, Z
local SIZE = Vector3.new(48, 32, 48) -- Terrain Editor Size X, Y, Z
local ADD_GRASS = true
local CHIP_CHANCE = 0.32
local OCCUPANCY = 0.45
local GRID = 4

assert(SIZE.X > 0 and SIZE.Y > 0 and SIZE.Z > 0, "Enter a positive selection size.")
local half = SIZE / 2
local region = Region3.new(CENTER - half, CENTER + half):ExpandToGrid(GRID)
local nx, ny, nz = region.Size.X / GRID, region.Size.Y / GRID, region.Size.Z / GRID
assert(nx * ny * nz <= 250000, "Select a smaller patch of Terrain.")
local origin = region.CFrame.Position - region.Size / 2 + Vector3.new(region.Size.X + 12, 0, 0)
local voxels = workspace.Terrain:ReadVoxelChannels(region, GRID, {"SolidOccupancy"}).SolidOccupancy
local rng = Random.new(42)

local preview = Instance.new("Model")
preview.Name = "RuggedTerrain_Preview"
local count = 0
local slate = Color3.fromRGB(105, 113, 123)
local grass = Color3.fromRGB(95, 118, 60)

local function rock(x, y, z)
    return x >= 1 and x <= nx and y >= 1 and y <= ny and z >= 1 and z <= nz
        and voxels[x][y][z] >= OCCUPANCY
end

local function exposed(x, y, z)
    return y < ny and rock(x, y, z) and not rock(x, y + 1, z)
end

local dirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}}
local function grassTop(x, y, z)
    if not exposed(x, y, z) then return false end
    local neighbors = 0
    for _, dir in ipairs(dirs) do
        if exposed(x + dir[1], y, z + dir[2]) then neighbors += 1 end
    end
    return neighbors >= 3
end

local function make(class, name, size, cf, grassy, collision)
    assert(count < 3000, "Too many parts. Try a smaller patch; no preview was placed.")
    local p = Instance.new(class)
    p.Name, p.Size, p.CFrame = name, size, cf
    p.Anchored, p.CanCollide, p.CanTouch = true, collision, false
    p.CanQuery = collision
    p.Material = grassy and Enum.Material.Grass or Enum.Material.Slate
    p.Color = grassy and grass or slate:Lerp(Color3.fromRGB(70, 77, 89), rng:NextNumber(0, 0.25))
    p.Parent = preview
    count += 1
end

local function merge(y, hasCell, grassy)
    local taken = {}
    local function free(x, z)
        return not taken[(z - 1) * nx + x] and hasCell(x, y, z)
    end
    for z = 1, nz do
        for x = 1, nx do
            if free(x, z) then
                local w, d = 1, 1
                local maxW, maxD = rng:NextInteger(3, 10), rng:NextInteger(2, 5)
                while w < maxW and x + w <= nx and free(x + w, z) do w += 1 end
                while d < maxD and z + d <= nz do
                    local fits = true
                    for dx = 0, w - 1 do
                        if not free(x + dx, z + d) then fits = false; break end
                    end
                    if not fits then break end
                    d += 1
                end
                for dz = 0, d - 1 do
                    for dx = 0, w - 1 do taken[(z + dz - 1) * nx + x + dx] = true end
                end
                local height = grassy and 0.337 or GRID
                local cy = grassy and (y * GRID + height / 2) or ((y - 0.5) * GRID)
                local pos = origin + Vector3.new((x - 1 + w / 2) * GRID, cy, (z - 1 + d / 2) * GRID)
                make("Part", grassy and "Vale Grass" or "Slate Shelf",
                    Vector3.new(w * GRID, height, d * GRID), CFrame.new(pos), grassy, true)
            end
        end
    end
end

for y = 1, ny do
    merge(y, rock, false)
    if ADD_GRASS then merge(y, grassTop, true) end
    for z = 2, nz - 1 do
        for x = 2, nx - 1 do
            if exposed(x, y, z) and rng:NextNumber() < CHIP_CHANCE then
                local first = rng:NextInteger(1, #dirs)
                for i = 0, #dirs - 1 do
                    local dir = dirs[(first + i - 1) % #dirs + 1]
                    local dx, dz = dir[1], dir[2]
                    if not rock(x + dx, y, z + dz) and not rock(x + dx, y + 1, z + dz) then
                        local out = Vector3.new(dx, 0, dz)
                        local depth, h = rng:NextNumber(0.7, 1.65), rng:NextNumber(0.75, 1.65)
                        local pos = origin + Vector3.new((x - 0.5) * GRID, y * GRID - h / 2, (z - 0.5) * GRID)
                            + out * (GRID / 2 + depth / 2 - 0.04)
                        make("WedgePart", "Slate Break", Vector3.new(rng:NextNumber(1.7, 3.8), h, depth),
                            CFrame.lookAt(pos, pos + out), false, false)
                        break
                    end
                end
            end
        end
    end
end

assert(count > 0, "No Terrain found. Check CENTER and SIZE against the Terrain Editor.")
preview.Parent = workspace
game:GetService("Selection"):Set({preview})
print(("Created %d preview parts. Original Terrain untouched."):format(count))
