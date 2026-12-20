function shared.recoil(kick)
    return {kick = kick, aimed = kick * 0.7}
end

shared.longGun = {
    scale = 0.78,
    grip = {0, 0.095, 0.27}, support = {-0.018, 0.066, -0.234}, muzzle = {0, 0.095, -0.625},
    kick = 0.035, flash = true, tracer = "ffe994",
}
shared.handgun = {
    scale = 0.75,
    grip = {0, 0.095, 0.56}, support = {-0.075, 0.005, -0.025}, muzzle = {0, 0.095, -0.21},
    kick = 0.035, flash = true, tracer = "ffe994", pitch = 1.3,
}

-- Build matching part and support-hand tracks from each gun's magazine well.
function shared.magazineChange(y, z, angle)
    local magazine, hand = {}, {}
    local function hold(t, x, h, depth, tilt, visible)
        local c, s = math.cos(tilt), math.sin(tilt)
        magazine[#magazine + 1] = {t, x, h - c*y + s*z, depth - s*y - c*z, tilt, 0, 0, visible}
        hand[#hand + 1] = {t, x - 0.038, h - 0.018, depth, 0, 0, 0, 1}
    end
    local function slide(t, distance)
        hold(t, 0, y - distance * math.cos(angle), z - distance * math.sin(angle), 0, 1)
    end
    hand[1] = {0.04, -0.09, y, z, 0, 0, 0, 0}
    slide(0.21, 0)
    slide(0.35, 0.19)
    -- Put the old magazine away at the belt and reach for the next one.
    hold(0.49, -0.154, -0.289, 0.122, 0.55, 1)
    hold(0.50, -0.154, -0.289, 0.122, 0.55, 0)
    hold(0.55, -0.214, -0.254, 0.128, 0.55, 0)
    hold(0.56, -0.214, -0.254, 0.128, 0.55, 1)
    slide(0.68, 0.19)
    slide(0.80, 0)
    slide(0.84, 0)
    hand[#hand + 1] = {0.99, -0.09, y, z, 0, 0, 0, 0}

    local function raise(t, weight, lift)
        return {t, 0.224, 0.377 + lift, -0.25, 0.23, -0.09, 0.52, weight}
    end
    local function turn(t, weight)
        return {t, 0, 0, 0, 0, -1.13, 0, weight}
    end
    return {
        grip = {raise(0, 0, 0), raise(0.20, 1, 0), raise(0.75, 1, 0),
            raise(0.80, 1, 0.018), raise(0.85, 1, 0), raise(1, 0, 0)},
        torso = {turn(0, 0), turn(0.20, 1), turn(0.84, 1), turn(1, 0)},
        support = hand,
        magazine = magazine,
    }
end
