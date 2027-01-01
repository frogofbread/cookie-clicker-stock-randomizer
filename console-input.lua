io.write("Enter price: ")
price = tonumber(io.read())

io.write("Enter stock ID: ")
id = tonumber(io.read())

io.write("Enter mode name: ")
modename = io.read()

io.write("Enter time till mode change (1-70): ")
ttmc = tonumber(io.read())
ttmc = math.max(1, math.min(70, ttmc or 1))

io.write("Enter delta: ")
delta = tonumber(io.read())

io.write("Enter bank level (Enter for 1): ")
banklevel = tonumber(io.read()) or 1

io.write("Enter Supreme Intellect dragon boost (Enter for 0): ")
dragonboost = tonumber(io.read()) or 0

-- actual code below do not touch

local function random_float(min, max)
  return min + math.random() * (max - min)
end

local function choose(arr)
  return arr[math.random(#arr)]
end

local modenames = {"stable", "slow rise", "slow fall", "fast rise", "fast fall", "chaotic"}

function modeidcreator()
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

function changevalue()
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
    price = price + math.random() * 5
  elseif modeid == 4 then
    delta = delta - 0.15 * (math.random() - 0.1)
    price = price - math.random() * 5
  elseif modeid == 5 then
    delta = delta + 0.3 * (math.random() - 0.5)
  end

  price = price + (resting - price) * 0.01

  if globD ~= 0 and math.random() < globP then
    price = price - (1 + delta * math.random() ^ 3 * 7) * globD
    price = price - globD * (1 + math.random() ^ 3 * 7)
    delta = delta + globD * (1 + math.random() * 4)
    ttmc = 0
  end

  price = price + (random_float(-1, 1)) ^ 11 * 3
  delta = delta + 0.1 * (math.random() - 0.5)
  if math.random() < 0.15 then
    price = price + (math.random() - 0.5) * 3
  end
  if math.random() < 0.03 then
    price = price + (math.random() - 0.5) * (10 + 10 * dragonboost)
  end
  if math.random() < 0.1 then
    delta = delta + (math.random() - 0.5) * (0.3 + 0.2 * dragonboost)
  end
  if modeid == 5 then
    if math.random() < 0.5 then
      price = price + (math.random() - 0.5) * 10
    end
    if math.random() < 0.2 then
      delta = (math.random() - 0.5) * (2 + 6 * dragonboost)
    end
  end
  if modeid == 3 and math.random() < 0.3 then
    delta = delta + (math.random() - 0.5) * 0.1
    price = price + (math.random() - 0.7) * 10
  end
  if modeid == 3 and math.random() < 0.03 then
    modeid = 4
    modename = "fast fall"
  end
  if modeid == 4 and math.random() < 0.3 then
    delta = delta + (math.random() - 0.5) * 0.1
    price = price + (math.random() - 0.3) * 10
  end

  if price > (100 + (banklevel - 1) * 3) and delta > 0 then
    delta = delta * 0.9
  end

  price = price + delta
  if price < 5 then
    price = price + (5 - price) * 0.5
  end
  if price < 5 and delta < 0 then
    delta = delta * 0.95
  end
  price = math.max(price, 1)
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

modeidcreator()
changevalue()
modechanger()

print("price: " .. price .. "\nmode: " .. modename .. "\ntime to mode change: " .. ttmc .. "\ndelta: " .. delta)
