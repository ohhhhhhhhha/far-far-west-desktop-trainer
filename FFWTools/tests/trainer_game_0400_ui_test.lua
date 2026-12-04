package.path='FFWTools/src/FFWTrainer/Scripts/?.lua;FFWTools/tests/?.lua;'..package.path
local T=require('testlib')
local function panel(e,onAction)
 local Mouse=dofile('FFWTools/src/FFWTrainer/Scripts/MousePanel.lua')
 return Mouse.new{host=e.object('Host'),root=e.object('Canvas'),tree=e.object('Tree'),font=e.object('Font'),
  controller=e.controller,getController=function() return e.controller end,
  library=StaticFindObject('/Script/UMG.WidgetBlueprintLibrary'),onAction=onAction}
end
T.test('buttons use the template Button_Tab and bind no delegate from Lua',function()
 local e=dofile('FFWTools/tests/overlay_mouse_engine.lua').install()
 local actions=0;local p=panel(e,function() actions=actions+1 end)
 local entry=p:button('x',{text='X',action='x',x=0,y=0,width=90,height=32});p:show()
 T.eq(entry.button,entry.host.Button_Tab,'clicks come from the game-wired template button')
 T.eq(#entry.button.OnClicked.bindings,1,'only the game wiring, no OnClicked:Add from Lua')
 T.eq(entry.host.WidgetTree.RootWidget.kind,'Overlay','the template tree is kept')
 T.eq(entry.label.Visibility,1,'the clipped template caption row is hidden')
 e.click(entry.button);T.eq(actions,1)
 entry.button.hovered=false;e.click(entry.button);T.eq(actions,1,'a release off the button is not a click')
 p:dispose();e.restore()
end)
T.test('the panel host falls back when UI_Joker_Informations is gone',function()
 local e=dofile('FFWTools/tests/overlay_mouse_engine.lua').install()
 StaticFindObject('/Game/Interfaces/UI_Joker_Informations.UI_Joker_Informations_C').destroyed=true
 local ui=require('TrainerUI').new{read=function()return {values={}}end};ui:toggle('resources')
 local r=require('CanvasView').new{getController=function()return e.controller end,layout=require('TrainerView').layout,viewport=function()return {width=1280,height=720,dpiScale=1}end}
 local lib=StaticFindObject('/Script/UMG.WidgetBlueprintLibrary');local create=lib.Create;local classes={}
 lib.Create=function(self,pc,class,owner) classes[#classes+1]=class.path;return create(self,pc,class,owner) end
 r:render(ui:model());T.eq(r.attached,true)
 T.eq(classes[1],'/Game/Interfaces/Spells/UI_Spell_Separator.UI_Spell_Separator_C')
 r:discard();e.restore()
end)
T.test('button captions are drawn as text above the buttons',function()
 local m={tabs={{id='resources',label='Resources',selected=true}},section='resources',rows={},page=1,pageCount=1,heading='',status='',query='',queryKey=0}
 local scene=require('TrainerView').layout(m,{width=1280,height=720,dpiScale=1})
 local captions=0
 for i,c in ipairs(scene.commands) do
  if c.kind=='button' then
   local t=scene.commands[i+1];T.eq(t.kind,'text');T.eq(t.text,c.text);T.eq(t.z,10);captions=captions+1
   T.eq(t.x>c.x and t.x+t.width<c.x+c.width,true,'caption is inset inside its button')
  end
 end
 T.eq(captions>0,true)
end)
T.finish()
