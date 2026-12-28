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

bridge = {

  --- Add Item to inventory either playerid or invId
  ---@param invId string | number Inventory ID or Player ID
  ---@param item string Item Name
  ---@param count number [Optional] Item Count
  ---@param slot number [Optional] Item Slot
  ---@param md table [Optional] Item Metadata
  ---@return boolean
  addItem  = function(invId, item, count, md, slot) 
    if type(invId) ~= 'number' then 
      return lib.print.info(('codem-inventory does not support adding items to non-player inventories yet.'))
    end 
    return exports['codem-inventory']:AddItem(invId, item, count, slot, md)
  end,

  --- Remove Item from inventory either playerid or invId
  ---@param invId string | number Inventory ID or Player ID
  ---@param item string Item Name
  ---@param count number [Optional] Item Count
  ---@param slot number [Optional] Item Slot
  ---@param md table [Optional] Item Metadata
  ---@return boolean
  removeItem = function(invId, item, count, md, slot)
    if type(invId) ~= 'number' then 
      return lib.print.info(('codem-inventory does not support removing items from non-player inventories yet.'))
    end 
    if md then 
      lib.print.info(('codem-inventory does not support removing items by metadata yet.'))
    end 
    return exports['codem-inventory']:RemoveItem(invId, item, count, slot)
  end,

  --- Check if player has item in inventory
  ---@param invId string | number Inventory ID or Player ID
  ---@param item string Item Name
  ---@param count number [Optional] Item Count
  ---@param slot number [Optional] Item Slot
  ---@param md table [Optional] Item Metadata
  ---@return nil | number | boolean  Returns nil if player does not have item, returns number of items if they have it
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

  --- Every item in a player's bag. Export names from codem.gitbook.io (mInventory Remake, server exports).
  getItems = function(invId)
    if type(invId) ~= 'number' then
      lib.print.info('codem-inventory does not support reading non-player inventories yet.')
      return {}
    end
    return normalAll(exports['codem-inventory']:GetInventory(lib.player.identifier(invId), invId))
  end,

  getItemBySlot = function(src, slot)
    if type(src) ~= 'number' then return false, 'DoesntSupportInvId' end
    local item = normal(exports['codem-inventory']:GetItemBySlot(src, slot), slot)
    if not item then return false, 'NoItem' end
    return item
  end,

  setMetadata = function(invId, slot, metadata)
    return exports['codem-inventory']:SetItemMetadata(invId, slot, metadata) ~= false
  end,

  editMetadata = function(invId, slot, metadata)
    return exports['codem-inventory']:SetItemMetadata(invId, slot, metadata) ~= false
  end,

  --- It has no "is there room" export: say yes, addItem says no.
  canCarryItem = function()
    return true
  end,

  getItemLabel = function(item)
    return exports['codem-inventory']:GetItemLabel(item)
  end,



  registerStash = function(id, data)
    return true, 'no_such_thing_on_codem_inventory'
  end,
  
}

return bridge
