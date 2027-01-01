value = 0.0
-- the current stock price
id = 0
-- the stock ID, determined by order shown in index (0-17)
modename = "stable"
-- the current mode of stock, PLEASE DO ALL LOWERCASE OR ELSE IT WILL BREAK
ttmc = 0
-- the time until the mode will change (1-70)
delta = 0.0
-- the background value that increases OR decreases price over time
banklevel = 1
-- the level of your Bank building
dragonboost = 0.0
-- the Supreme Intellect dragon aura multiplier (0 if you don't have it)

-- actual code below do not touch

ttmc = math.max(1, math.min(70, ttmc))

local function random_float(min, max)
  return min + math.random() * (max - min)
end

local function choose(arr)
  return arr[math.random(#arr)]
end

local modenames = {"stable", "slow rise", "slow fall", "fast rise", "fast fall", "chaotic"}

function modetoid() -- changes the mode name to mode ID
  if modename == "stable" then
    modeid = 0
  elseif modename == "slow rise" then
    modeid = 1
  elseif modename == "slow fall" then
    modeid = 2
  elseif modename == "fast rise" then
    modeid = 3
  elseif modename == "fast fall" then
    modeid = 4
  elseif modename == "chaotic" then
    modeid = 5
  end
end

function updatevalue()
  local resting = 10 + 10 * id + (banklevel - 1)

  -- global dip event, rolled once per tick for all stocks
  local globP = math.random()
  local globD = 0
  if math.random() < 0.1 + 0.1 * dragonboost then
    globD = (math.random() - 0.5) * 2
  end

  delta = delta * (0.97 + 0.01 * dragonboost)

  if modeid == 0 then
    delta = delta * 0.95
    delta = delta + 0.05 * (math.random() - 0.5)
  elseif modeid == 1 then
    delta = delta * 0.99
    delta = delta + 0.05 * (math.random() - 0.1)
  elseif modeid == 2 then
    delta = delta * 0.99
    delta = delta - 0.05 * (math.random() - 0.1)
  elseif modeid == 3 then
    delta = delta + 0.15 * (math.random() - 0.1)
    value = value + math.random() * 5
  elseif modeid == 4 then
    delta = delta - 0.15 * (math.random() - 0.1)
    value = value - math.random() * 5
  elseif modeid == 5 then
    delta = delta + 0.3 * (math.random() - 0.5)
  end

  value = value + (resting - value) * 0.01

  if globD ~= 0 and math.random() < globP then
    value = value - (1 + delta * math.random() ^ 3 * 7) * globD
    value = value - globD * (1 + math.random() ^ 3 * 7)
    delta = delta + globD * (1 + math.random() * 4)
    ttmc = 0
  end

  value = value + (random_float(-1, 1)) ^ 11 * 3
  delta = delta + 0.1 * (math.random() - 0.5)
  if math.random() < 0.15 then
    value = value + (math.random() - 0.5) * 3
  end
  if math.random() < 0.03 then
    value = value + (math.random() - 0.5) * (10 + 10 * dragonboost)
  end
  if math.random() < 0.1 then
    delta = delta + (math.random() - 0.5) * (0.3 + 0.2 * dragonboost)
  end
  if modeid == 5 then
    if math.random() < 0.5 then
      value = value + (math.random() - 0.5) * 10
    end
    if math.random() < 0.2 then
      delta = (math.random() - 0.5) * (2 + 6 * dragonboost)
    end
  end
  if modeid == 3 and math.random() < 0.3 then
    delta = delta + (math.random() - 0.5) * 0.1
    value = value + (math.random() - 0.7) * 10
  end
  if modeid == 3 and math.random() < 0.03 then
    modeid = 4
    modename = "fast fall"
  end
  if modeid == 4 and math.random() < 0.3 then
    delta = delta + (math.random() - 0.5) * 0.1
    value = value + (math.random() - 0.3) * 10
  end

  if value > (100 + (banklevel - 1) * 3) and delta > 0 then
    delta = delta * 0.9
  end

  value = value + delta
  if value < 5 then
    value = value + (5 - value) * 0.5
  end
  if value < 5 and delta < 0 then
    delta = delta * 0.95
  end
  value = math.max(value, 1)
end

function modechanger()
  ttmc = ttmc - 1
  if ttmc <= 0 then
    ttmc = math.random(1, 70)
    if math.random() < dragonboost and math.random() < 0.5 then
      modeid = 5
    elseif math.random() < 0.7 and (modeid == 3 or modeid == 4) then
      modeid = 5
    else
      modeid = choose({0, 1, 1, 2, 2, 3, 4, 5})
    end
    modename = modenames[modeid + 1]
  end
end

modetoid()
updatevalue()
modechanger()

-- print everything

print("price: " .. value .. "\nmode: " .. modename .. "\ntime to mode change: " .. ttmc .. "\ndelta: " .. delta)
