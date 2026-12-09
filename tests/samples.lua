local ns = {}
assert(loadfile(arg[1]))("BienNourri", ns)
local cases = {
 "Utiliser : Rend 72 points de vie en 18 sec. Vous devez rester assis pendant que vous mangez.",
 "Utiliser : Rend 1679 points de mana en 27 sec. Vous devez rester en position assise pendant que vous buvez.",
 "Utiliser : Rend 1679 points de mana en 27 sec. Vous devez rester en position assise pendant que vous buvez.",
 "Utiliser : Rend 1200 points de vie et 1200 points de mana en 30 sec. Vous devez rester assis pendant que vous mangez.",
 "Utiliser : Rend 841 points de vie en 27 sec. Vous devez rester assis pendant que vous mangez. Si vous passez au moins 10 s à manger, vous obtiendrez l'effet Bien nourri et bénéficierez d'un bonus de 12 à la compétence en pêche pendant 15 min. L'expérience que vous gagnez en éliminant des adversaires est également augmentée de 5 %. (1 s de recharge.)",
 "Utiliser : Rend 500 points de vie en 20 sec. Vous devez rester assis pendant que vous mangez. Si vous passez au moins 10 s à manger, vous serez bien nourri et courrez plus vite de 3 pendant 10 min.",
 "Utiliser : Rend 1338 points de vie en 30 sec. Vous devez rester assis pendant que vous mangez. Si vous passez au moins 10 s à manger, vous obtiendrez l'effet Bien nourri et bénéficierez d'un bonus de 15 à l'Endurance pendant 15 min. L'expérience que vous gagnez en éliminant des adversaires est également augmentée de 5 %. (1 s de recharge.)",
 "Utiliser : Rend 874 points de vie en 27 sec. Vous devez rester assis pendant que vous mangez. Si vous passez au moins 10 secondes à manger, vous serez bien nourri et gagnerez 12 points d'Endurance et d'Esprit pendant 15 min.",
 "Utiliser : Rend 552 points de vie en 21 sec. Vous devez rester assis pendant que vous mangez. Si vous passez au moins 10 s à manger, vous obtiendrez l'effet Bien nourri et gagnerez 6 points de mana toutes les 5 s pendant 15 min.",
 "Utiliser : Rend 1344 points de mana en 30 sec. Vous devez rester assis pendant que vous buvez.",
 "Utiliser : Rend 280 à 360 points de vie.",
 "Utiliser : Rend 455 à 585 points de mana.",
 "Utiliser : Rend instantanément 600 points de vie.",
 "Utiliser : Rend 720 à 880 points de mana et de vie.",
 "Utiliser : Rend 90 à 150 points de mana et 90 à 150 points de vie.",
 "Utiliser : Rend 1054 points de vie en 27 sec. Vous devez rester assis pendant que vous mangez. Si vous passez au moins 10 s à manger, vous obtiendrez l’effet Bien nourri et bénéficierez d’un bonus de 14 aux dégâts des sorts pendant 15 min. L’expérience que vous gagnez en éliminant des adversaires est également augmentée de 5 %. (1 s de recharge.)",
 "Utiliser : Augmente votre Force de 8 pendant 1 h.",
}
for _, c in ipairs(cases) do
  local out = ns.transform(c)
  print(out and out:gsub("|T133974[^|]*|t ","[cuisse] "):gsub("|T132793[^|]*|t ","[eau] "):gsub("|T134831[^|]*|t ","[fiole rouge] "):gsub("|T134852[^|]*|t ","[fiole bleue] "):gsub("|T136000[^|]*|t ","[fromage] "):gsub("|cffffffff",""):gsub("|cff40b0ff","<bleu:"):gsub("|cff1eff00","<vert:"):gsub("|cffffffff","<blanc:"):gsub("|c%x%x%x%x%x%x%x%x", "<"):gsub("|r", ">") or "(inchangé)")
  print("----")
end
