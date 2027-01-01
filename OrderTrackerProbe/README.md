# Order Tracker 0.1.0

Summarizes accepted random orders and highlights ready orders at the Order Pickup platform.

- Press **F9** to toggle the right-side list. Each row shows total required / quantity on the platform.
- Ready orders have a yellow outline on the order board. Each order is assessed independently, so orders may share the same stock.
- Checks item type and quantity, not quality.

Requires UE4SS 4.0.0. Close the game and copy `OrderTrackerProbe` into `FarmersDiary/Binaries/Win64/ue4ss/Mods/`. Replace the existing test version if present. Delete the folder to uninstall.

Tested on the host with items in crates. Loose items and guest-side behavior have not been verified.

## 中文

汇总已接受的随机订单，右侧列表显示商品图标以及**需求总数 / 取货平台已有数量**。按 **F9** 显示或隐藏列表。

当某笔已接受订单的物品全部备齐时，订单板上对应的纸张会显示黄色轮廓。每笔订单独立判断，多笔订单可能共用同一批平台物品。只判断物品种类和数量，不核对品质。

需要 UE4SS 4.0.0。关闭游戏，将 `OrderTrackerProbe` 文件夹复制到 `FarmersDiary/Binaries/Win64/ue4ss/Mods/`。如果已安装测试版，请直接覆盖；删除文件夹即可卸载。

已在房主端测试平台箱内物品；散放物品和访客端行为尚未验证。
