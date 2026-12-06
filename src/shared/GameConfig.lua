local Config = {}
Config.StartingCash = 750
Config.CustomerInterval = 14
Config.MaxCustomers = 8
Config.Menu = {
 {id="pizza",name="Margherita Pizza",culture="Italian",price=18,color=Color3.fromRGB(221,130,64)},
 {id="pasta",name="Creamy Alfredo",culture="Italian",price=21,color=Color3.fromRGB(244,216,151)},
 {id="sushi",name="Salmon Sushi Set",culture="Japanese",price=26,color=Color3.fromRGB(245,153,143)},
 {id="ramen",name="Tonkotsu Ramen",culture="Japanese",price=24,color=Color3.fromRGB(238,187,94)},
 {id="tteokbokki",name="Tteokbokki",culture="Korean",price=19,color=Color3.fromRGB(205,79,64)},
 {id="bibimbap",name="Bibimbap Bowl",culture="Korean",price=23,color=Color3.fromRGB(116,159,92)},
 {id="burger",name="Classic Burger",culture="American",price=17,color=Color3.fromRGB(190,119,65)},
 {id="taco",name="Street Tacos",culture="Mexican",price=18,color=Color3.fromRGB(225,180,85)},
 {id="curry",name="Butter Chicken",culture="Indian",price=22,color=Color3.fromRGB(206,117,52)},
 {id="croissant",name="French Croissant",culture="French",price=12,color=Color3.fromRGB(205,145,75)}
}
Config.CustomerTypes = {
 {name="Local",multiplier=1,color=Color3.fromRGB(115,164,133)},
 {name="Party",multiplier=1.5,color=Color3.fromRGB(225,150,190)},
 {name="VIP",multiplier=2.4,color=Color3.fromRGB(224,185,92)},
 {name="Celebrity",multiplier=2.8,color=Color3.fromRGB(163,145,219)},
 {name="Superhero",multiplier=2,color=Color3.fromRGB(105,157,220)},
 {name="K-pop Idol",multiplier=2.5,color=Color3.fromRGB(232,153,192)}
}
Config.FirstNames={"Ava","Noah","Mina","Leo","Sofia","Kai","Amara","Theo","Yuna","Mateo","Iris","Jin","Luca","Zara","Elliot","Hana","Milo","Nari"}
Config.LastNames={"Bennett","Kim","Rossi","Chen","Patel","Martin","Rivera","Park","Okafor","Sato","Silva","Moreau"}
Config.AgeGroups={"Child","Teen","Adult","Senior"}
Config.ButtonStyles={
 {name="Vanilla",color=Color3.fromRGB(244,226,194)},
 {name="Sage",color=Color3.fromRGB(177,198,169)},
 {name="Rose",color=Color3.fromRGB(224,173,174)},
 {name="Lavender",color=Color3.fromRGB(194,180,221)},
 {name="Midnight",color=Color3.fromRGB(63,69,84)}
}
Config.ExteriorStyles={
 {name="Garden",color=Color3.fromRGB(125,159,117)},
 {name="Rose Cafe",color=Color3.fromRGB(211,157,164)},
 {name="Coastal",color=Color3.fromRGB(125,174,190)},
 {name="Classic",color=Color3.fromRGB(176,139,103)}
}
return Config