local function log(s) print('[OrderTracker] '..tostring(s)..'\n') end
local function valid(o) return o ~= nil and o:IsValid() end
local CORE='CoreInfo_72_BE2E8DD74A302805C997E08E7E1B7931'
local QTY='Quantity_75_CC4AC80B4918F0BDF84844BDE701FC1C'
local ING='IngredientData_35_27BB711B42D435C09CF723BDEC6040C8'
local ITEM='Item_8_D833038E49FFA5BD4057A7A266B4D233'
local NEED='Quantity_6_9F1D21884A50D10603E5EDB47D06FD1F'
local RANDOM='RandomOrder_53_68332E3F46AB89126D1915A6052308C1'
local GUID='OrderGuid_56_CD3E95F24268FD4700C57C80F57030BA'
local shown=true
local ui=nil
local lastText=''
local marked={}
local function id(o) if valid(o) then return o:GetFullName() end end
local function guid(o)
    local g=o[GUID]
    return string.format('%s:%s:%s:%s',tostring(g.A),tostring(g.B),tostring(g.C),tostring(g.D))
end
local function scan()
    local stock, required, orders = {}, {}, {}
    for _, p in ipairs(FindAllOf('BP_OrderBoardDropOff_C') or {}) do
        if valid(p) and p:GetFullName():find('Level_MainWorld',1,true) then
            local refs={}; p.Box:GetOverlappingActors(refs,nil)
            for _, ref in ipairs(refs) do
                local a=ref:get()
                if valid(a) and a:GetFullName():find('BP_Crate_C',1,true) then
                    local s=a.ArrayCollectedItemInfo
                    local k=id(s[CORE]); local n=tonumber(s[QTY]) or 0
                    if k and n>0 then stock[k]=(stock[k] or 0)+n end
                end
            end
        end
    end
    for _, b in ipairs(FindAllOf('BP_OrderBoard_C') or {}) do
        if valid(b) and b:GetFullName():find('Level_MainWorld',1,true) then
            local list=b.AcceptedOrders
            for i=1,#list do
                local o=list[i]
                if o[RANDOM] then
                    local parts={}; local a=o[ING]
                    for j=1,#a do
                        local v=a[j][ITEM]; local k=id(v.ItemInfo[CORE]); local n=tonumber(a[j][NEED]) or 0
                        if k then
                            local x=required[k] or {name=v.Name:ToString(),need=0,vendor=v,ingredient=a[j]}; x.need=x.need+n; required[k]=x
                            parts[k]=(parts[k] or 0)+n
                        end
                    end
                    orders[guid(o)]=parts
                end
            end
        end
    end
    local lines={}; for k,x in pairs(required) do lines[#lines+1]={name=x.name,need=x.need,have=stock[k] or 0,vendor=x.vendor,ingredient=x.ingredient} end
    table.sort(lines,function(a,b) return a.name<b.name end)
    local text={'Random orders   need / on platform'}
    for _,x in ipairs(lines) do text[#text+1]=string.format('%s   %d / %d',x.name,x.need,x.have) end
    if #lines==0 then text[#text+1]='No accepted random orders' end
    return table.concat(text,'\n'),orders,stock,lines
end
local function create(pc,hud)
    local path='/Game/GameplayFramework/UIs/OrderBoardSytem/WBP_OrderBoardIngredientInfoWidget'
    local cls=StaticFindObject(path..'.WBP_OrderBoardIngredientInfoWidget_C')
    if not valid(cls) then cls=StaticFindObject('/Script/AssetRegistry.Default__AssetRegistryHelpers'):GetAsset({PackageName=FName(path,EFindName.FNAME_Add),AssetName=FName('WBP_OrderBoardIngredientInfoWidget_C',EFindName.FNAME_Add)}) end
    local lib=StaticFindObject('/Script/UMG.Default__WidgetBlueprintLibrary')
    local w=lib:Create(pc,cls,pc)
    local tree=w.WidgetTree
    local function make(c) return StaticConstructObject(StaticFindObject('/Script/UMG.'..c),tree) end
    local canvas=make('CanvasPanel')
    local box=make('SizeBox')
    box:SetWidthOverride(300)
    local panel=make('VerticalBox')
    local titleBorder=make('Border')
    titleBorder:SetBrushColor({R=0.08,G=0.23,B=0.22,A=0.9})
    titleBorder:SetPadding({Left=12,Top=7,Right=12,Bottom=7})
    local title=make('TextBlock')
    local reference=hud.WBP_HUDOrderInfo.TXT_DeliveryLocation
    if valid(reference) then
        title.Font.FontObject=reference.Font.FontObject
        title.Font.TypefaceFontName=reference.Font.TypefaceFontName
        title.Font.Size=reference.Font.Size
    else title.Font.Size=16 end
    title:SetText(FText('Accepted orders  |  Need / On platform'))
    title:SetColorAndOpacity({SpecifiedColor={R=1,G=1,B=1,A=1},ColorUseRule=0})
    titleBorder:SetContent(title)
    panel:AddChildToVerticalBox(titleBorder)
    local background=make('Border')
    background:SetBrushColor({R=0.025,G=0.025,B=0.025,A=0.75})
    background:SetPadding({Left=5,Top=5,Right=5,Bottom=5})
    local rows=make('VerticalBox')
    background:SetContent(rows); panel:AddChildToVerticalBox(background); box:AddChild(panel)
    local slot=canvas:AddChildToCanvas(box)
    slot:SetAnchors({Minimum={X=1,Y=0},Maximum={X=1,Y=0}}); slot:SetAlignment({X=1,Y=0}); slot:SetAutoSize(true); slot:SetPosition({X=-25,Y=300})
    tree.RootWidget=canvas; w:SetVisibility(shown and 3 or 1)
    local outer=hud.Canvas_Outer:AddChildToCanvas(w)
    outer:SetAnchors({Minimum={X=0,Y=0},Maximum={X=1,Y=1}}); outer:SetOffsets({Left=0,Top=0,Right=0,Bottom=0})
    ui={w=w,canvas=hud.Canvas_Outer,rows=rows,box=box,slot=slot,cls=hud.WBP_HUDOrderInfo.WBP_NPCOrderInfoEntryWidget:GetClass(),lib=lib,pc=pc,header=title}
    lastText=''; log('HUD created with native order rows')
end
local function paint(lines)
    ui.rows:ClearChildren()
    for _,line in ipairs(lines) do
        local row=ui.lib:Create(ui.pc,ui.cls,ui.pc)
        row:Setup(line.ingredient)
        row.QuantityText:SetText(FText(string.format('%d / %d',line.need,line.have)))
        ui.rows:AddChildToVerticalBox(row)
    end
    if #lines==0 then
        local t=StaticConstructObject(StaticFindObject('/Script/UMG.TextBlock'),ui.w.WidgetTree)
        t.Font.FontObject=ui.header.Font.FontObject
        t.Font.TypefaceFontName=ui.header.Font.TypefaceFontName
        t.Font.Size=14
        t:SetText(FText('No accepted random orders'))
        ui.rows:AddChildToVerticalBox(t)
    end
end
local function position(hud)
    local ref=hud.WBP_HUDOrderInfo
    if not valid(ref) then return end
    local ok,size=pcall(function() return ref:GetCachedGeometry():GetLocalSize() end)
    if ok and size and size.X>50 and size.X<1000 then
        ui.box:SetWidthOverride(size.X)
        ui.slot:SetPosition({X=-25,Y=math.max(80, math.min(700, 25+size.Y+10))})
    end
end
local function update()
    local pc
    for _,p in ipairs(FindAllOf('BP_FDPlayerController_C') or {}) do
        if valid(p) and p:IsLocalPlayerController() and valid(p.Pawn) then pc=p; break end
    end
    if not pc then return end
    local h=pc:GetHUD(); if not valid(h) or not valid(h.GameFrontEnd) then return end
    local hud=h.GameFrontEnd.WBP_HUD; if not valid(hud) or not valid(hud.Canvas_Outer) then return end
    if not ui or not valid(ui.w) or not valid(ui.canvas) then create(pc,hud) end
    local txt,orders,stock,lines=scan()
    position(hud)
    if txt~=lastText then paint(lines); lastText=txt; log('Updated: '..txt:gsub('\n',' | ')) end
    for _,p in ipairs(FindAllOf('BP_OrderBoardPaper_C') or {}) do
        if valid(p) then
            local key=guid(p.OrderData); local needs=orders[key]; local ready=needs~=nil
            if ready then for k,n in pairs(needs) do if (stock[k] or 0)<n then ready=false; break end end end
            local addr=p:GetAddress()
            if ready~= (marked[addr]==true) then
                if valid(p.Widget) then
                    p.Plane:SetRenderCustomDepth(ready)
                    marked[addr]=ready or nil
                    log('Paper '..key..' ready='..tostring(ready))
                end
            end
        end
    end
end
RegisterKeyBind(Key.F9,function() ExecuteInGameThread(function() shown=not shown; if ui and valid(ui.w) then ui.w:SetVisibility(shown and 3 or 1) end; log('HUD visible='..tostring(shown)) end) end)
LoopInGameThreadWithDelay(1500,function() local ok,e=pcall(update); if not ok then log('Update error: '..tostring(e)) end end)
log('Loaded. F9 toggles the list.')
