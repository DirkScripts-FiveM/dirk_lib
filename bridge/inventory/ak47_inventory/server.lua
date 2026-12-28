-- ak47_inventory bridge
-- Export names + argument orders are from its docs: docs.menanak47.com/esx/ak47_inventory/exports/server
-- (28/12: slot, carry and metadata calls used qb-inventory's names, which it does not have).

local INV = 'ak47_inventory'

-- One item as dirk_lib hands it out: { name, slot, count, metadata, label, weight }, whatever this inventory calls them
-- (`amount` + `info` on the qb family). Item info that was never set can be an empty string: that is no metadata.
local function normal(item, slot)
  if type(item) ~= 'table' or not item.name then return nil end
  local md = item.metadata
  if type(md) ~= 'table' then md = item.info end
  return {
    name     = item.name,
    slot     = item.slot or slot,
    count    = item.count or item.amount or 0,
    metadata = type(md) == 'table' and md or {},
    label    = item.label,
    weight   = item.weight,
  }
end

local function normalAll(items)
  local out = {}
  if type(items) ~= 'table' then return out end
  for key, item in pairs(items) do
    local it = normal(item, tonumber(key))
    if it then out[#out + 1] = it end
  end
  return out
end

local bridge

RegisterNetEvent(('%s:openInventory'):format(cache.resource), function(invId, data)
  local src = source
  exports[INV]:OpenInventory(src, invId, {
    label = data.label or 'Stash',
    slots = data.maxSlots or 32,
    maxweight = data.maxWeight or 64000,
  })
end)

bridge = {
  ---@param invId string | number
  ---@param item string
  ---@param count number
  ---@param md table
  ---@param slot number
  addItem = function(invId, item, count, md, slot)
    return exports[INV]:AddItem(invId, item, count, slot, md)
  end,

  removeItem = function(invId, item, count, md, slot)
    if md and not slot then
      for _, it in ipairs(bridge.getItems(invId)) do
        if it.name == item and it.count >= (count or 1) and lib.table.compare(it.metadata, md) then slot = it.slot break end
      end
      if not slot then return false end
    end
    return exports[INV]:RemoveItem(invId, item, count, slot)
  end,

  hasItem = function(invId, item, count, md, slot)
    local total = 0
    for _, it in ipairs(bridge.getItems(invId)) do
      if it.name == item and (not slot or it.slot == slot) and (not md or lib.table.compare(it.metadata, md)) then
        total += it.count
      end
    end
    -- Fewer than asked for is a no, as on ox_inventory: scripts only check for a yes.
    return total >= math.max(count or 1, 1) and total or false
  end,

  --- Every item in a player's bag or a stash.
  getItems = function(invId)
    return normalAll(exports[INV]:GetInventoryItems(invId))
  end,

  getItemBySlot = function(src, slot)
    local item = normal(exports[INV]:GetSlot(src, slot), slot)
    if not item then return false, 'NoItem' end
    return item
  end,

  setMetadata = function(invId, slot, metadata)
    return exports[INV]:SetItemInfo(invId, slot, metadata)
  end,

  editMetadata = function(invId, slot, metadata)
    return exports[INV]:SetItemInfo(invId, slot, metadata)
  end,

  getItemLabel = function(item)
    local item_exists = lib.FW?.Shared?.Items[item]
    if not item_exists then return false, 'NoLabel' end
    return item_exists.label
  end,

  --- Look up a single item's record by name. ak47_inventory mirrors
  --- ox_inventory's `Items(name)` shape natively.
  ---@param name string
  ---@return table?
  item = function(name)
    local result = exports[INV]:Items(name)
    if not result then return nil end
    return result
  end,

  canCarryItem = function(src, item, count, md)
    return exports[INV]:CanAddItem(src, item, count)
  end,

  registerStash = function(id, data)
    return exports[INV]:CreateStash(id, data.label or 'Stash', data.maxSlots or 32, data.maxWeight or 64000)
  end,
}

return bridge
