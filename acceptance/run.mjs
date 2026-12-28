// 验收可执行测试（逻辑层纯函数，Node 运行）：node acceptance/run.mjs
// 与 reference/battle/*.gd 同一规格：伤害 max(1,攻-防)、速度降序同速队伍优先、冷却、药水上限、通关判定。
const calc = (atk, def) => Math.max(1, atk - def);
const heal = (hp, max, amt) => Math.min(max, hp + amt);
const order = (units) => [...units].sort((a, b) =>
  b.speed - a.speed || (a.side === "party" ? -1 : 1));
const skillReady = (cdLeft) => cdLeft <= 0;

let fails = 0;
const check = (name, cond, detail) => {
  console.log(`${cond ? "PASS" : "FAIL"} ${name} ${detail}`);
  if (!cond) fails++;
};

// A 速度高者先行动（宁17 > 守卫12 > 澈11）
const q = order([
  { name: "澈", speed: 11, side: "party" },
  { name: "守卫", speed: 12, side: "enemy" },
  { name: "宁", speed: 17, side: "party" },
]).map((u) => u.name).join(",");
check("A", q === "宁,守卫,澈", `order=${q}`);

// B 伤害 = max(1, 攻击-防御)
check("B", calc(18, 6) === 12 && calc(5, 9) === 1, `calc(18,6)=${calc(18,6)} calc(5,9)=${calc(5,9)}`);

// C 技能冷却未满不可释放
check("C", skillReady(2) === false && skillReady(0) === true, `cd2=${skillReady(2)} cd0=${skillReady(0)}`);

// D 药水回复不超过 HP 上限（+40）
check("D", heal(100, 120, 40) === 120 && heal(50, 120, 40) === 90, `heal(100,120,40)=${heal(100,120,40)}`);

// E 6 场全胜触发通关（按规格数值自动模拟，技能优先、残血喝药）
const party = [
  { name: "岚", max: 120, hp: 120, atk: 18, def: 6, spd: 14, power: 30, cd: 3, left: 0, rev: 1, side: "party" },
  { name: "澈", max: 95, hp: 95, atk: 22, def: 4, spd: 11, power: 26, cd: 2, left: 0, rev: 1, side: "party" },
  { name: "宁", max: 80, hp: 80, atk: 15, def: 8, spd: 17, power: 40, cd: 4, left: 0, rev: 1, side: "party" },
];
const enemies = [
  { hp: 60, atk: 12, def: 2, spd: 8, exp: 30 }, { hp: 80, atk: 14, def: 3, spd: 10, exp: 42 },
  { hp: 100, atk: 16, def: 4, spd: 13, exp: 55 }, { hp: 125, atk: 18, def: 5, spd: 9, exp: 68 },
  { hp: 150, atk: 20, def: 5, spd: 15, exp: 80 }, { hp: 180, atk: 22, def: 6, spd: 12, exp: 90 },
];
let potions = 3, exp = 0, wins = 0;
for (const e0 of enemies) {
  const e = { ...e0, side: "enemy" };
  party.forEach((u) => (u.left = 0));
  let rounds = 0;
  while (e.hp > 0 && party.some((u) => u.hp > 0) && rounds++ < 100) {
    for (const u of order([...party.filter((x) => x.hp > 0), e])) {
      if (u.hp <= 0 || e.hp <= 0) continue;
      if (u.side === "enemy") {
        const t = party.filter((x) => x.hp > 0).sort((a, b) => a.hp - b.hp)[0];
        t.hp -= calc(e.atk, t.def);
        if (t.hp <= 0 && t.rev > 0) { t.rev--; t.hp = Math.floor(t.max / 2); }
      } else if (u.hp <= 35 && potions > 0) { potions--; u.hp = heal(u.hp, u.max, 40); }
      else if (skillReady(u.left) && u.name !== "宁") { u.left = u.cd; e.hp -= calc(u.power, e.def); }
      else e.hp -= calc(u.atk, e.def);
    }
    party.forEach((u) => (u.left = Math.max(0, u.left - 1)));
  }
  if (e.hp <= 0) { wins++; exp += e.exp; }
}
check("E", wins === 6 && exp === 365, `wins=${wins}/6 exp=${exp} party_hp=${party.map((u) => u.hp).join("/")}`);

console.log(fails === 0 ? "ALL_PASS" : `FAILURES=${fails}`);
process.exit(fails === 0 ? 0 : 1);
