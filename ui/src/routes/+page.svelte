<style>
.hide { display: none; }
.rolled-score { border: 1px solid black; border-radius: 5px; display: block; min-width: 165px; padding: 3px; margin-bottom: 3px;}
.rolled-score:hover { background-color: yellow; cursor: pointer; }
.rolled-score.selected { color: white; background-color: green; }
.rolled-score.assigned { background-color: #aaa; }
.ability-score:hover { background-color: yellow; cursor: pointer; }
.ability-score:hover ul { background-color: white; cursor: normal; }
.assigned-score { font-weight: bold; }
#race_details>div { width: 30%; margin-right: 10px; }
.fake-link { color: blue; text-decoration: underline; cursor: pointer; }
.outer-tooltip {color: blue; cursor: pointer;}
.tooltip { display: none; }
.outer-tooltip:hover {color: white; }
.outer-tooltip:hover .tooltip {display: inline; color: black;}
</style>

<script>
  import { GODS } from '$lib/index.js';
  import { SPELLS } from '$lib/spells.js';
function roll(dieString) {
  let dice = parseInt(dieString.split("d")[0]);
  let type = parseInt(dieString.split("d")[1]);
  let sum = 0;
  let rolls = [];
  for (let i = 0; i< dice; i++) {
    const result = (1+ Math.floor(Math.random() * type));
    rolls.push(result);
    sum += result;
  }
  return {sum, rolls};
}

const RULES = {
  magic: {
    all: [
      "All spell-casters must rest for at least eight hours before engaging in spell memorization. Each spell must be memorized separately; the time required varies by spell level, at a rate of 15 minutes per spell level (DMG p. 40).",
      "All spell-casters must fulfill the required Components of the spell to cast it.",
      "Verbal Components must be spoken loud and clear. Somatic Components must be done by free range of movement. Material Components are consumed at the time of casting unless specified otherwise.",
      "Failure to fulfill a Component spoils the spell. (This is why grappling a caster is a viable tactic, as is picking his pockets or shutting him up.)",
      "Spells, once cast, are wiped from the caster's memory (PHB p.40, DMG p.40).",
      "A spell-caster that casts in combat must declare which spell he intends to cast before Initiative is rolled. (DMG p. 61, 65). He has no Dexterity bonus to Armor Class while casting, and he automatically spoils the attempt if he gets hit or fails a Saving Throw (DMG p. 65).",
      "Spell-casting in combat is very risky by default. The Dungeon Master's Guide advices against it in favor of using devices to achieve those ends.",
//      "The spell-caster has to stop on a dime, concentrate on proper execution of the spell and the manipulation of its components, and maintain that focus until the spell is complete. If he attempts to defend himself, find his components lacking, or takes any injury at all then his attempt to use magic fails and that spell is ruined and lost.",
//      "High risk, high reward things like that incentivize situational awareness and best-case usage of resources; don't throw a Fireball when a Molotov Cocktail will do, and don't cast it at all when you can use an item or minion that does it for you.",
//      "Clerics, Druids, et. al., will have far easier time accessing their spells so long as they remain in good standing with their Patron. Magic-Users, Illusionists, and Rangers need to protect their spellbooks to maintain access to their spells.",
//      "All of them need to track their material spell components; this is no different than tracking rations, water, or arrows. Downtime should involve restocking what got spent at the table. This is a valid adventure opportunity, and will generate playable scenarios by itself.",
      "Spell-casting is best done before or after combat, either to avoid encounters or to shape one to the party's advantage.",
//      "High level spell-casters gain the power to shape entire regions to their liking, granting them advantages well beyond what spell descriptions alone can account for, which is part of why they are respected and feared.",
//      "They are able to sponsor parties to procure things that they need, reward them with items, and otherwise turn into Patrons of a more ordinary sort purely as a logical outgrowth of the incentives they have built into their Classes and the rules for magic in the game.",
    ],
    divine: [
      "All Clerics and Druid (including those of other Classes who get access to their spells, such as Bards, Paladins, and Rangers) must choose a Patron God (DMG p. 38).",
      "They are Clients to a cosmic Patron. In return for the power they access and wield, they are subject to calls to perform services for said Patron (ibid).",
      "1st and 2nd level spells may be learned and used without the intervention of any cosmic being. 3rd through 5th level spells must be granted to the spell-caster by the Patron’s divine servants. 6th and 7th level spells are granted directly by the Patron. All such spell access is at the Patron’s discretion (ibid).",
      "Yes, this does mean that your man can get spells he did not ask for. Take the hint.",
      "They do not need to maintain spellbooks.",
    ],
    arcane: [
      "Magic-Users and Illusionists are required to maintain spellbooks to access and use the spells of their Class.",
      "In addition to those automatically granted for a brand new 1st level character (DMG p. 39), these Classes automatically gain one spell when they gain a level which is presumed to be added to that spellbook (ibid).",
      "All other spells must be negotiated with others of their Class (ibid), recovered as Treasure, or created as the result of Spell Research (DMG p. 115).",
    ]
  }
};
const GENDERS = {
  male: {
    key: 'male',
    name: 'Male',
  },
  female: {
    key: 'female',
    name: 'Female',
  },
};

const ABILITY_NAMES = {
  str: 'STRENGTH',
  con: 'CONSTITUTION',
  dex: 'DEXTERITY',
  'int': "INTELLIGENCE",
  wis: "WISDOM",
  cha: "CHARISMA",
};

const ABILITY_EFFECTS = {
  str: {
    to_hit: {
      name: "Hit Probability",
      description: "to your \"to hit\" dice roll in melee combat",
      3: -3, 4: -2, 5: -2, 6: -1, 7: -1,
      8: 0, 9: 0, 10: 0, 11: 0, 12: 0, 13: 0,
      14: 0, 15: 0, 16: 0, 17: 1, 18: 1,
      exceptional: {
        50: 1, 75: 2,
        90: 2, 99: 2,
        100: 3
      }
    },
    damage: {
      name: "Damage Adjustment",
      description: "to your \"damage\" dice roll in melee combat",
      3: -1, 4: -1, 5: -1, 6: 0, 7: 0,
      8: 0, 9: 0, 10: 0, 11: 0, 12: 0, 13: 0,
      14: 0, 15: 0, 16: 1, 17: 1, 18: 2,
      exceptional: {
        50: 3, 75: 3,
        90: 4, 99: 5,
        100: 6
      }
    },
    weight: {
      name: "Weight Allowance",
      description: "gold pieces above the normal max for unencumbered movement (where 10 gold = 1 lb)",
      3: -350, 4: -250, 5: -250, 6: -150, 7: -150,
      8: 0, 9: 0, 10: 0, 11: 0, 12: 100, 13: 100,
      14: 200, 15: 200, 16: 350, 17: 500, 18: 750,
      exceptional: {
        50: 1000, 75: 1250,
        90: 1500, 99: 2000,
        100: 3000
      }
    },
    doors: {
      name: "Open Stuck/Heavy Doors on",
      description: "or less out of 6. Successive attempts may be made at no penalty, but each such attempt requires time and makes considerable noise.",
      3: 1, 4: 1, 5: 1, 6: 1, 7: 1,
      8: 2, 9: 2, 10: 2, 11: 2, 12: 2, 13: 2,
      14: 2, 15: 2, 16: 3, 17: 3, 18: 3,
      exceptional: {
        50: 3, 75: 4,
        90: 4, 99: 4,
        100: 5
      }
    },
    bars_and_gates: {
      name: "% to Bend Bars/Lift Gates",
      description: "% chance the character has of bending normal soft iron bars or of lifting a vertically moving gate",
      3: 0, 4: 0, 5: 0, 6: 0, 7: 0,
      8: 1, 9: 1, 10: 2, 11: 2, 12: 4, 13: 4,
      14: 7, 15: 7, 16: 10, 17: 13, 18: 16,
      exceptional: {
        50: 20, 75: 25,
        90: 30, 99: 35,
        100: 40
      }
    },
  }
};
const RACES = {
  dwarf: {
    key: 'dwarf',
    name: 'Dwarf',
    ability_mod: {
      con: 1, cha: -1,
    },
    ability_limits: {
      str: { min: 8, max: {
        female: 17, male: 18,
      } },
      dex: { max: 17 },
      cha: { max: 16 },
      con: { min: 12 },
    },
    allowed_classes: {
      fighter: 9,
      thief: 0, // 0 = unlimited level cap
      assassin: 9,
    },
    multi_classing: true,
    saving_throws: {
      combat_source: ['wand','staff','rod','spell'],
      poison: true,
      rate: 1,
      per: 3.5,
      ability: 'con',
    },
    languages: ['dwarven', 'gnome', 'goblin', 'kobold', 'orcish', 'common'],
    language_limit: 2,
    infravision: 60,
    detection: {
      slope: 0.75,
      new_construction: 0.75,
      tunnel: 0.75,
      sliding_walls: 0.66,
      pit_traps: 0.5,
      falling_block_traps: 0.5,
      stonework_traps: 0.5,
      underground_depth: 0.5,
    },
    combat_to_hit_racial_enemies: {
      amount: 1,
      races: ['half-orcs', 'goblins', 'hobgoblins', 'orcs']
    },
    racial_enemy_combat_reduction: {
      amount: 4,
      races: ['ogres', 'trolls', 'ogre magi', 'giants', 'titans']
    },
  },
  elf: {
    key: 'elf',
    name: 'Elf',
    ability_mod: { dex: 1, con: -1 },
    ability_limits: {
      str: { max: {
        female: 16, male: 18,
      } },
      int: { min: 8 },
      dex: { min: 7 },
      cha: { min: 8 },
      con: { min: 6 },
    },
    allowed_classes: {
      fighter: 7,
      magic: 11,
      thief: 0,
      assassin: 10,
    },
  },
  gnome: {
    key: 'gnome',
    name: 'Gnome',
    ability_limits: {
      str: { min: 6, max: {
        female: 15, male: 18,
      } },
      int: { min: 7 },
      con: { min: 8 },
    },
    allowed_classes: {
      fighter: 6,
      illusionist: 7,
      thief: 0,
      assassin: 8,
    },
  },
  half_elf: {
    key: 'half_elf',
    name: 'Half-Elf',
    ability_limits: {
      str: { max: {
        female: 17, male: 18,
      } },
      int: { min: 4 },
      dex: { min: 6 },
      con: { min: 6 },
    },
    allowed_classes: {
      cleric: 5,
      druid: 0,
      fighter: 8,
      ranger: 8,
      magic: 8,
      thief: 0,
      assassin: 11,
    },
  },
  halfling: {
    key: 'halfling',
    name: 'Halfling',
    ability_mod: { str: -1, dex: 1 },
    ability_limits: {
      str: { min: 6, max: {
        female: 14, male: 17,
      } },
      int: { min: 6 },
      wis: { max: 17 },
      dex: { min: 8 },
      con: { min: 10 },
    },
    allowed_classes: {
      fighter: 6,
      thief: 0,
    },
  },
  half_orc: {
    key: 'half_orc',
    name: 'Half-Orc',
    ability_mod: { str: 1, con: 1, cha: -2 },
    ability_limits: {
      str: { min: 6 },
      int: { max: 17 },
      wis: { max: 14 },
      dex: { max: 14 },
      cha: { max: 12 },
      con: { min: 13 },
    },
    allowed_classes: {
      cleric: 4,
      fighter: 10,
      thief: 8,
      assassin: 0,
    },
  },
  human: {
    key: 'human',
    name: 'Human',
    allowed_classes: {
      cleric: 0,
      druid: 0,
      fighter: 0,
      paladin: 0,
      ranger: 0,
      magic: 0,
      illusionist: 0,
      thief: 0,
      assassin: 0,
      monk: 0,
    },
  },
};

const CLASSES = {
  cleric: {
    key: "cleric",
    name: "Cleric",
    blurb: "This class of character bears a certain resemblance to religious orders of knighthood of medieval times. The cleric is dedicated to a deity, or deities, and at the same time a skilled combatant at arms. The cleric can be of any alignment save True neutral, depending upon that of the deity the cleric serves. All clerics have certain holy symbols which aid them and give power to their spells. All are likewise forbidden to use edged and/or pointed weapons which shed blood. All clerics have their own spells, bestowed upon them by their deity for correct and diligent prayers and deeds. A study of the spells usable by clerics will convey the main purpose of the cleric. That is, the cleric serves to fortify, protect, and revitalize.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-188",
    hit_die: 'd8',
    max_hit_dice: 8,
    spells_at: 1, // 1 = right away, 0 = never
    level_maximum: 0, // 0 = infinity
    armor: 'any',
    shield: 'any',
    weapons: ['club','flail','hammer','mace','staff'],
    oil: true,
    poison: false,
    ability_minimums: {
      str: 6, int: 6,
      wis: 9, dex: 3,
      con: 6, cha: 6,
    },
    xp_bonus: {
      wis: 16,
    },
    allowed_alignments: ['lg','ln','le','ng','ne','cg','cn','ce'],
    xp: {
      1 : {
        title: 'Acolyte',
        start: 0,
        hp: 'd8',
      },
      2 : {
        title: 'Adept',
        start: 1501,
        hp: 'd8',
      },
      3 : {
        title: 'Priest',
        start: 3001,
        hp: 'd8',
      },
      4 : {
        title: 'Curate',
        start: 6001,
        hp: 'd8',
      },
      5 : {
        title: 'Curate',
        start: 13001,
        hp: 'd8',
      },
      6 : {
        title: 'Canon',
        start: 27501,
        hp: 'd8',
      },
      7 : {
        title: 'Lama',
        start: 55001,
        hp: 'd8',
      },
      8 : {
        title: 'Patriarch',
        start: 110001,
        hp: 'd8',
      },
      9 : {
        title: 'High Priest',
        start: 225001,
        hp: 'd8',
      },
      10 : {
        title: 'High Priest',
        start: 450001,
        hp: 2,
      },
      11 : {
        title: 'High Priest',
        start: 675001,
        hp: 2,
      },
      12 : {
        title: 'High Priest',
        start: 900001,
        hp: 2,
      },
      13 : {
        title: 'High Priest',
        start: 900001 + (225000 * 1),
        hp: 2,
      },
      14 : {
        title: 'High Priest',
        start: 900001 + (225000 * 2),
        hp: 2,
      },
      15 : {
        title: 'High Priest',
        start: 900001 + (225000 * 3),
        hp: 2,
      },
    },
    spell_count: {
      1 :  { 1: 1 },
      2 :  { 1: 2 },
      3 :  { 1: 2, 2: 1 },
      4 :  { 1: 3, 2: 2 },
      5 :  { 1: 3, 2: 3, 3: 1 },
      6 :  { 1: 3, 2: 3, 3: 2 },
      7 :  { 1: 3, 2: 3, 3: 2, 4: 1 },
      8 :  { 1: 3, 2: 3, 3: 3, 4: 2 },
      9 :  { 1: 4, 2: 4, 3: 3, 4: 2, 5: 1 },
      10 : { 1: 4, 2: 4, 3: 3, 4: 3, 5: 2 },
      11 : { 1: 5, 2: 4, 3: 4, 4: 3, 5: 2, 6: 1 },
      12 : { 1: 6, 2: 5, 3: 5, 4: 3, 5: 2, 6: 2 },
      13 : { 1: 6, 2: 6, 3: 6, 4: 4, 5: 2, 6: 2 },
      14 : { 1: 6, 2: 6, 3: 6, 4: 5, 5: 3, 6: 2 },
      15 : { 1: 7, 2: 7, 3: 7, 4: 5, 5: 4, 6: 2 },
      16 : { 1: 7, 2: 7, 3: 7, 4: 6, 5: 5, 6: 3, 7: 1 },
    },
    spell_limits: { 6: { wis: 17 }, 7: { wis: 18 }},
    magic_type: 'divine',
    allowed_spells: [
      'bless', 'command', 'create_water', 'cure_light_wounds', 'detect_evil', 'detect_magic',
      'light', 'protection_from_evil', 'purify_food_and_drink', 'remove_fear', 'resist_cold', 'sanctuary'
    ],
  },
  druid: {
    key: "druid",
    name: "Druid",
    blurb: "The druid is a sub-class of clerics. They are the only True Neutrals, viewing good and evil, law and chaos, as balancing forces of nature which are necessary for the continuation of all things. It will be noted that the spells usable by druids are more attuned to nature and the outdoors than are the spells of other clerics or magic-users. Nonetheless, druids serve to strengthen, protect, and revitalize as the usual cleric does. Druids can be visualized as medieval cousins of what the ancient Celtic sect of Druids would have become had it survived the Roman conquest. They hold trees (particularly oak and ash), the sun, and the moon as deities. Mistletoe is the holy symbol of druids, and it gives power to their spells. They have an obligation to protect trees and wild plants, crops, and to a lesser extent, their human followers and animals. Thus, druids will never destroy woodlands or crops no matter what the circumstances. Even though a woods, for example, were evilly hostile, druids would not destroy it, although nothing would prevent them from changing the nature of the place if the desire and wherewithal existed. In similar fashion, they avoid slaying wild animals or even domestic ones except as necessary for self-preservationand sustenance. If druids observe any creature destroying their charges, the druids are unlikely to risk their lives to prevent the destruction. Rather, it is probable that the druids will seek retribution and revenge at a later date as opportunity presents itself.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-87e",
    hit_die: 'd8',
    max_hit_dice: 14,
    spells_at: 1, // 1 = right away, 0 = never
    level_maximum: 14, // 0 = infinity
    armor: 'leather',
    shield: 'wood',
    weapons: ['club','dagger','dart','hammer','scimitar','sling','spear','staff'],
    oil: true,
    poison: true,
    ability_minimums: {
      str: 6, con: 6,
      int: 6, cha: 15,
      wis: 12, dex: 6,
    },
    allowed_alignments: ['nn'],
  },
  fighter: {
    key: "fighter",
    name: "Fighter",
    blurb: "Fighters are the strongest of characters in regards to sheer physical strength, and they are the best at hand-to-hand combat. When a fighter ottains 9th level (Lord), he or she may opt to establish a freehold. This is done by building some type of castle and clearing the area in a radius of 20 to 50 miles around the stronghold, making it free from all sorts of hostile creatures.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-ac6",
    hit_die: 'd10',
    max_hit_dice: 9,
    spells_at: 0, // 1 = right away, 0 = never
    level_maximum: 0, // 0 = infinity
    armor: 'any',
    shield: 'any',
    weapons: 'any',
    oil: true,
    poison: true,
    ability_minimums: {
      int: 3, str: 9,
      wis: 6, dex: 6,
      con: 7, cha: 6,
    },
    allowed_alignments: ['lg','ln','le','ng','nn','ne','cg','cn','ce'],
  },
  paladin: {
    key: "paladin",
    name: "Paladin",
    blurb: "A paladin character is a fighter sub-class, but unlike normal fighters, all paladins must begin as lawful good in alignment and always remain lawful good or absolutely lose all of the special powers which are given to them. They have both fighting abilities and limited spell powers at high level. Law and good deeds are the meat and drink of paladins. If they ever knowingly perform an act which is chaotic in nature, they must seek a high level (7th or above) cleric of lawful good alignment, confess their sin, and do penance as prescribed by the cleric. If a paladin should ever knowingly and willingly perform on evil act, he or she loses the status of paladinhood immediately and irrevocably. All benefits are then lost, and no deed or magic can restore the character to palodinhood; he or she is ever after a fighter.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-1e7",
    hit_die: 'd10',
    max_hit_dice: 9,
    spells_at: 9, // 1 = right away, 0 = never
    level_maximum: 0, // 0 = infinity
    armor: 'any',
    shield: 'any',
    weapons: 'any',
    oil: true,
    poison: false,
    ability_minimums: {
      str: 12, int: 9,
      wis: 13, dex: 6,
      con: 9, cha: 17,
    },
    allowed_alignments: ['lg'],
  },
  ranger: {
    key: "ranger",
    name: "Ranger",
    blurb: "Rangers are a sub-class of fighter who are adept at woodcraft, tracking, scouting, and infiltration and spying. All rangers must be of good alignment, although they can be lawful, chaotic, or neutral otherwise. In addition to considerable prowess as fighters, rangers have druidic and magical spell capabilities when they attain high level; thus, they are very formidable opponents.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-63f",
    hit_die: 'd8',
    max_hit_dice: 10,
    extra_starting_hit_die: true,
    spells_at: 8, // 1 = right away, 0 = never
    level_maximum: 0, // 0 = infinity
    armor: 'any',
    shield: 'any',
    weapons: 'any',
    oil: true,
    poison: true,
    ability_minimums: {
      str: 13, int: 13,
      wis: 14, dex: 6,
      con: 14, cha: 6,
    },
    allowed_alignments: ['lg','ng','cg'],
  },
  magic: {
    key: "magic",
    name: "Magic-User",
    blurb: "Magic-users draw upon arcane powers in order to exercise their profession. While they have mighty spells of offensive, defensive, and informational nature, magic-usersare very weak in combat. When a magic-user begins his or her profession, the character is usually assumed to possess a strange tome in which he or she has scribed the formulae for some of the spells known to the character. This spell book, and each book later added (as the magic-user advances in levels of ability, a book of spells for each higher level of spells which become usable will have to have been prepared through study and research), must be maintained by the magic-user. He or she must memorize and prepare for the use of each spell, and its casting makes it necessary to reabsorb the incantation by consulting the proper book of spells before it can again be cast. As with all other types of spells, those of magic-users must be spoken or read aloud.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-635",
    hit_die: 'd4',
    max_hit_dice: 11,
    spells_at: 1, // 1 = right away, 0 = never
    level_maximum: 0, // 0 = infinity
    armor: 'none',
    shield: 'none',
    weapons: ['dagger','dart','staff'],
    oil: true,
    poison: true,
    ability_minimums: {
      str: 3, int: 9,
      wis: 6, dex: 6,
      con: 6, cha: 6,
    },
    allowed_alignments: ['lg','ng','cg','ln','nn','cn','le','ne','ce'],
    magic_type: 'arcane',
    allowed_spells: [
      "affect_normal_fires",
      "burning_hands",
      "charm_person",
      "comprehend_languages",
      "dancing_lights",
      "detect_magic",
      "enlarge",
      "erase",
      "feather_fall",
      "find_familiar",
      "friends",
      "hold_portal",
      "identify",
      "jump",
      "light",
      "magic_missile",
      "mending",
      "message",
      "nystuls_magic_aura",
      "protection_from_evil",
      "push",
      "read_magic",
      "shield",
      "shocking_grasp",
      "sleep",
      "spider_climb",
      "tensers_floating_disc",
      "unseen_servant",
      "ventriloquism",
      "write"
    ],
    spell_count: {
      1 :  { 1: 1 },
      2 :  { 1: 2 },
      3 :  { 1: 2, 2: 1 },
      4 :  { 1: 3, 2: 2 },
      5 :  { 1: 4, 2: 2, 3: 1 },
      6 :  { 1: 4, 2: 2, 3: 2 },
      7 :  { 1: 4, 2: 3, 3: 2, 4: 1 },
      8 :  { 1: 4, 2: 3, 3: 3, 4: 2 },
      9 :  { 1: 4, 2: 3, 3: 3, 4: 2, 5: 1 },
      10 : { 1: 4, 2: 4, 3: 3, 4: 2, 5: 2 },
      11 : { 1: 4, 2: 4, 3: 4, 4: 3, 5: 3 },
      12 : { 1: 4, 2: 4, 3: 4, 4: 4, 5: 4, 6: 1 },
      13 : { 1: 5, 2: 5, 3: 5, 4: 4, 5: 4, 6: 2 },
      14 : { 1: 5, 2: 5, 3: 5, 4: 4, 5: 4, 6: 2, 7: 1 },
      15 : { 1: 5, 2: 5, 3: 5, 4: 5, 5: 5, 6: 2, 7: 1 },
      16 : { 1: 5, 2: 5, 3: 5, 4: 5, 5: 5, 6: 3, 7: 2, 8: 1 },
      17 : { 1: 5, 2: 5, 3: 5, 4: 5, 5: 5, 6: 3, 7: 3, 8: 2 },
      18 : { 1: 5, 2: 5, 3: 5, 4: 5, 5: 5, 6: 3, 7: 3, 8: 2, 9: 1 },
      19 : { 1: 5, 2: 5, 3: 5, 4: 5, 5: 5, 6: 3, 7: 3, 8: 3, 9: 1 },
      20 : { 1: 5, 2: 5, 3: 5, 4: 5, 5: 5, 6: 3, 7: 3, 8: 3, 9: 2 },
    },
  },
  illusionist: {
    key: "illusionist",
    name: "Illusionist",
    blurb: "Illusionists form a sub-class of magic-users, and in most respects they conform to the characteristics of the latter. While being equal, or even slightly inferior, to normal magic-users in most respects, illusionists have different and highly effective spells to employ. A perusal of the number and types of spells usable by illusionists will reveal that they are at least as powerful as normal magic-users and possibly slightly more potent at very high levels. The power of illusionists due to their spells is offset, however, by the limitations placed upon the magic items they can use.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-aa3",
    hit_die: 'd4',
    max_hit_dice: 10,
    spells_at: 1, // 1 = right away, 0 = never
    level_maximum: 0, // 0 = infinity
    armor: 'none',
    shield: 'none',
    weapons: ['dagger','dart','staff'],
    oil: true,
    poison: true,
    ability_minimums: {
      str: 3, int: 15,
      wis: 6, dex: 16,
      con: 3, cha: 6,
    },
    allowed_alignments: ['lg','ng','cg','ln','nn','cn','le','ne','ce'],
  },
  thief: {
    key: "thief",
    name: "Thief",
    blurb: "The profession of thief is not dishonorable, albeit is neither honorable nor highly respected in some quarters. All thieves are neutral or evil, although they can be neutral good (rarely), and of lawful or chaotic nature. Most thieves tend towards evil. Thieves are principally meant to take by cunning and stealth. The primary functions of a thief are: 1) picking pockets, 2) opening locks, 3) finding/removing traps, 4) moving silently, and 5) hiding in shadows. Secondary functions of a thief are: 1) listening at doors to detect sounds behind them, 2) ascendingand descendingvertical surfaces such as walls, and 3) back stabbing those who happen upon the thief in the performance of his or her profession.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-eb3",
    hit_die: 'd6',
    max_hit_dice: 10,
    spells_at: 10, // 1 = right away, 0 = never
    level_maximum: 0, // 0 = infinity
    armor: 'leather',
    shield: 'none',
    weapons: ['club','dagger','dart','sling','sword'],
    oil: true,
    poison: true,
    ability_minimums: {
      str: 6, int: 6,
      wis: 3, dex: 9,
      con: 6, cha: 6,
    },
    allowed_alignments: ['ng','ln','nn','cn','le','ne','ce'],
  },
  assassin: {
    key: "assassin",
    name: "Assassin",
    blurb: "Assassins are a sub-class of the thieves, and they have the functions of the latter as well as their own. Assassins are evil in alignment. An assassin character need not be a member of the Assassins Guild of the town or city he or she dwells in, but all non-player assassin characters are members of such guilds. Any assassin discovered in a guild area who is not a member of the local Assassins Guild will be invited to join, thus coming under the authority and command of the Guildmoster Assassin. The assossin character need not join, but he or she will be under sentence of death if the character performs on assassination while not a guild member. The primary function of assassins is killing. They may use poison-ingested or insinuated by weapon. Poison ingested must be put into the food or drink, and the character performing this action must detail exactly when, where, and how the poisoning will be done.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-34a",
    hit_die: 'd6',
    max_hit_dice: 15,
    spells_at: 12, // 1 = right away, 0 = never
    level_maximum: 14, // 0 = infinity
    armor: 'leather',
    shield: 'any',
    weapons: 'any',
    oil: true,
    poison: true,
    ability_minimums: {
      str: 12, int: 11,
      wis: 6, dex: 12,
      con: 6, cha: 3,
    },
    allowed_alignments: ['le','ne','ce'],
  },
  monk: {
    key: "monk",
    name: "Monk",
    blurb: "The monk is the most unusual of all characters, the hardest to qualify for, and perhaps, the mast deadly. Monks are monastic aesthetics who practice rigorous mental and physical training and discipline in order to become superior. Therefore they must always be lawful in alignment, although they can be evil, good, or neutral with respect to their approach to lawfulness. A monk who for any reason lases this lawful alignment loses all monk abilities and must begin again as a first level character. Monks have no spell ability, cannot wear armor or use a shield, and not even flaming ail is usable by them. This seems to make a weak character class indeed. But this impression is false, for monks have their own special attack and defense capabilities, certain other powers, and most of the abilities of the thief class and some clerical-type capabilities as well. So, while the class has drawbacks, it is very strong.",
    description_link: "https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-c65",
    hit_die: 'd4',
    max_hit_dice: 17,
    extra_starting_hit_die: true,
    spells_at: 0, // 1 = right away, 0 = never
    level_maximum: 17, // 0 = infinity
    armor: 'none',
    shield: 'none',
    weapons: ['bo stick','club','crossbow','dagger','hand axe','javelin','jo stick','pole arm','spear','staff'],
    oil: false,
    poison: true,
    ability_minimums: {
      str: 15, int: 6,
      wis: 15, dex: 15,
      con: 11, cha: 6,
    },
    allowed_alignments: ['lg','ln','le'],
  },
};

const ALIGNMENTS = {
  lg: {
    key: 'lg',
    name: 'Lawful Good',
  },
  ng: {
    key: 'ng',
    name: 'Neutral Good',
  },
  cg: {
    key: 'cg',
    name: 'Chaotic Good',
  },
  ln: {
    key: 'ln',
    name: 'Lawful Neutral',
  },
  nn: {
    key: 'nn',
    name: 'True Neutral',
  },
  cn: {
    key: 'cn',
    name: 'Chaotic Neutral',
  },
  le: {
    key: 'le',
    name: 'Lawful Evil',
  },
  ne: {
    key: 'ne',
    name: 'Neutral Evil',
  },
  ce: {
    key: 'ce',
    name: 'Chaotic Evil',
  },
};

/* Each player develops the abilities of his or her character through random number generation (by means of dice rolling) to determine the basic characteristics of the persona, the abilities.
The player then decides what race the character is,
what the character's class is,
the alignment of the character,
and what the character's name is to be.
The character will speak certain languages determined by race, class, and alignment.
He or she will have a certain amount of gold pieces tobeginwith,
and these funds will be used to purchase equipment needed for adventuring.
Finally, each character begins with a certain number of hit points, as determined by the roll of the die (or dice) commensurate with the character's class.
All characters begin at 1st level. All of this is completely explained in the following paragraphs. */
// STATE
let hide_rules = false;
let name = "Pennyworth Biddlefarthing";
let gender = GENDERS.male.key;
let originalRolls = [];
let scores = [];
let currentlySelectedScore = null;
let abilityAssignment = {}; // 'con' : numeric index in `scores`
let race = '';
let klass = '';
let exceptionalStrength = null;
$: exceptionalCategory = (() => {
  if (exceptionalStrength === null) return null;
  if (exceptionalStrength === 100) return 100;
  if (exceptionalStrength >= 91) return 99;
  if (exceptionalStrength >= 76) return 90;
  if (exceptionalStrength >= 51) return 75;
  return 50;
})();
let firstSpell = '';
let alignment = '';
let deity = '';
let expandedAbility = {};
//$: allowedDeities = Object.keys(GODS).filter((k)=> GODS[k].alignment === alignment);
$: blockedRaceNotes = Object.values(RACES).map(race => {
  if (!race.ability_limits) {
    return null;
  }
  let result = [];
  for (let n in ABILITY_NAMES) {
    const currentAbility = scores[abilityAssignment[n]];
    const limits = race.ability_limits[n];
    if (!limits) {
      continue;
    }
    if (limits.min && limits.min > currentAbility) {
      result.push(`${race.name} requires ${ABILITY_NAMES[n]} of ${limits.min} or more (currently at ${currentAbility}).`);
    }
  }
  return result;
}).filter(a => !!a).flat();
$: allowedRaces = Object.values(RACES).filter(race => {
  if (!race.ability_limits) {
    return true;
  }
  let raceIsAllowed = true;
  for (let n in ABILITY_NAMES) {
    const currentAbility = scores[abilityAssignment[n]];
    const limits = race.ability_limits[n];
    if (!limits) {
      continue;
    }
    if (limits.min && limits.min > currentAbility) {
      raceIsAllowed = false;
    }
  }
  return raceIsAllowed;
});
$: allowedClasses = Object.values(CLASSES).filter(klass => {
  if (race === '') { return false; }
  const raceAllowed = Object.keys(RACES[race].allowed_classes);
  if (!raceAllowed.includes(klass.key)) {
    return false;
  }

  const limits = klass.ability_minimums;
  for (let ability in limits) {
    const score = scores[abilityAssignment[ability]];
    if (limits[ability] > score) {
      return false;
    }
  }
  return true;
});
$: blockedClassNotes = Object.values(CLASSES).map(klass => {
  if (race === '') { return false; }
  const raceAllowed = Object.keys(RACES[race].allowed_classes);
  if (!raceAllowed.includes(klass.key)) {
    return null;
  }

  let result = [];
  const limits = klass.ability_minimums;
  for (let ability in limits) {
    const score = scores[abilityAssignment[ability]];
    if (limits[ability] > score) {
      result.push(`${klass.name}: ${ABILITY_NAMES[ability]} below minimum of ${limits[ability]}.`);
    }
  }
  return result;
}).filter(a => !!a).flat();
$: allowedAlignments = Object.values(ALIGNMENTS).filter(a => {
  if (klass === '') { return false; }
  const allowed = CLASSES[klass].allowed_alignments || [];
  if (allowed.includes(a.key)) {
    return true;
  }
  return false;
});
$: allScoresPicked = Object.keys(abilityAssignment).length === 6;
$: adjustedAbilityScores = (() => {
  if (allScoresPicked) {
    let base = {
      str: scores[abilityAssignment.str],
      con: scores[abilityAssignment.con],
      dex: scores[abilityAssignment.dex],
      int: scores[abilityAssignment.int],
      wis: scores[abilityAssignment.wis],
      cha: scores[abilityAssignment.cha],
    };
    if (race === '') { return base; }
    let r = RACES[race].ability_mod;
    if (!r) { return base; }
    for (let abilityKey in r) {
      base[abilityKey] += r[abilityKey];
    }
    return base;
  } else {
    return null;
  }
})();
$: highEnoughMentalScoresForPsionics = adjustedAbilityScores && (adjustedAbilityScores.int >= 16 || adjustedAbilityScores.cha >= 16 || adjustedAbilityScores.wis > 16);

function rollAttributes() {
  if (originalRolls.length === 0) { // we haven't rolled yet
    for (let i = 0; i < 6; i++) {
      const {sum, rolls} = roll("4d6");
      originalRolls = [...originalRolls, rolls.map(r => `&#98${55+r};`).join(", ")];
      const score = rolls.sort().splice(1).reduceRight((i,j) => i+j, 0);
      scores = [...scores, score];
    }
  } else {
    alert("already rolled, you cheater");
  }
}

function selectScore(index) {
  if (index === currentlySelectedScore) {
    currentlySelectedScore = null;
  } else {
    currentlySelectedScore = index;
  }
}

function selectAbility(abilityKey) {
  if (currentlySelectedScore === null) {
    return alert("click on a score you rolled first");
  }
  // clear previous abilities which were assigned this score
  for (let k in abilityAssignment) {
    if (abilityAssignment[k] === currentlySelectedScore) {
      delete abilityAssignment[k];
    }
  }
  abilityAssignment = {...abilityAssignment, [abilityKey] : currentlySelectedScore};
  currentlySelectedScore = null;
}

function rollExceptionalStrength() {
  if (exceptionalStrength === null) {
    const {sum, rolls} = roll("1d100");
    exceptionalStrength = sum;
  } else {
    alert("come on, you only get to roll once dude");
  }
}
</script>

<div class="main-content">
  <h1>AD&D 1e Character Creator</h1>
  <h3>Basic Info</h3>

  <!-- name -->
  <p style="display: flex;">
    <strong style="width: 70px">Name</strong>
    <input type="text" style="width: 200px" bind:value={name}>
  </p>

  <!-- gender -->
  <p style="display: flex;">
    <strong style="width: 70px">Gender</strong>
    <select bind:value={gender} style="width: 200px; height: 19px">
      {#each Object.values(GENDERS) as gender}
        <option value={gender.key}>{gender.name}</option>
      {/each}
    </select>
    {#if gender == GENDERS.female.key}
      <i style="margin-left: 10px; width: 500px;">Note that female characters typically have slightly lower maximum strength scores than male characters are allowed, but are otherwise equal.</i>
    {/if}
  </p>

  <!-- roll -->
  {#if name !== ''}
    <h3>Abilities</h3>
    <p>All scores are recorded and arranged in the order the player desires. 4d6 are rolled, and the lowest die (or one of the lower) is discarded.</p>
    <button on:click={rollAttributes}>Roll for ability scores</button>
  {/if}

  <!-- ability scores -->
  {#if scores.length > 0 }
    <div style="display: flex;">
      <div style="width: 50%">
        <p style="font-weight: bold">Scores</p>
        <ul style="display: flex; justify-content: space-between; flex-wrap: wrap; padding: 0;">
          {#each scores as score, index}
            <li
              class="rolled-score {currentlySelectedScore === index ? "selected" : ""} {Object.values(abilityAssignment).includes(index) ? "assigned" : ""}"
              on:click={() => selectScore(index)}
            >
              {score} from <span style="font-size: 22px; line-height: 16px;">{@html originalRolls[index]}</span>
            </li>
          {/each}
        </ul>
      </div>
      <div style="max-width: 40%">
        <p>Assign your scores to abilities:</p>
        <ul>
          {#each Object.keys(ABILITY_NAMES) as k}
            <li class="ability-score" on:click={() => selectAbility(k)}>
              <span>{ABILITY_NAMES[k]}</span>
              <span class="assigned-score">
                {abilityAssignment[k] !== undefined
                  ? ( adjustedAbilityScores && adjustedAbilityScores[k] !== scores[abilityAssignment[k]]
                    ? `${adjustedAbilityScores[k]} (modified)`
                    : scores[abilityAssignment[k]]
                    )
                  : ""}
              </span>
              {#if abilityAssignment[k] !== undefined }
                <span class="fake-link" on:click|stopPropagation={() => expandedAbility[k] = !expandedAbility[k]}>{#if expandedAbility[k]}hide{:else}show{/if} details</span>
              {/if}
              {#if k === 'str' && adjustedAbilityScores && adjustedAbilityScores.str >= 18 && exceptionalStrength}
                <span>/ {exceptionalStrength}</span>
              {/if}
              {#if abilityAssignment[k] !== undefined && ABILITY_EFFECTS[k] && expandedAbility[k] }
                <ul>
                  {#each Object.values(ABILITY_EFFECTS[k]) as detail}
                    <li>{detail.name}: 
                      {#if detail.exceptional && exceptionalCategory}
                        +{detail.exceptional[exceptionalCategory]}
                      {:else}
                        {detail[scores[abilityAssignment[k]]] >= 0 ? "+" : ""}{detail[scores[abilityAssignment[k]]]}
                      {/if}
                      <span class="outer-tooltip">?<span class="tooltip">{detail.description}</span></span>
                    </li>
                  {/each}
                </ul>
              {/if}
            </li>
          {/each}
        </ul>
      </div>
    </div>
  {/if}

  <!-- race -->
  {#if allScoresPicked }
    <h3>
      Race
      <select bind:value={race}>
        <option value=""></option>
        {#each allowedRaces as race}
          <option value={race.key}>{race.name}</option>
        {/each}
      </select>
    </h3>
    {#if race !== ''}
      <div id="race_details" style="display: flex;">
        {#if blockedRaceNotes.length > 0}
          <div>
            <h4>Race Options Note</h4>
            {#each blockedRaceNotes as note}
              <p>{note}</p>
            {/each}
          </div>
        {/if}
        <div>
          <h4>Allowed Classes</h4>
          {#if race === "human" }
            <p>any class, no level limitations</p>
          {:else}
            {#each Object.keys(RACES[race].allowed_classes) as classKey}
              <p>{CLASSES[classKey].name} ({#if RACES[race].allowed_classes[classKey] === 0}no level cap{:else}max level {RACES[race].allowed_classes[classKey]}{/if})</p>
            {/each}
          {/if}
        </div>
        {#if !!RACES[race].ability_mod }
          <div>
            <h4>Racial Ability Bonus</h4>
            {#each Object.keys(RACES[race].ability_mod) as abilityKey}
              <p>{ABILITY_NAMES[abilityKey]}: {#if RACES[race].ability_mod[abilityKey] > 0}+{/if}{RACES[race].ability_mod[abilityKey]}</p>
            {/each}
          </div>
        {/if}
      </div>
    {/if}
  {/if}

  <!-- class -->
  {#if allScoresPicked && race !== '' }
    <div style="display: flex;">
      <h3>Class</h3>
      <select bind:value={klass} style="height: 20px; margin-top: 21px; margin-left: 10px; margin-right: 20px;">
        <option value=""></option>
        {#each allowedClasses as k}
          <option value={k.key}>{k.name}</option>
        {/each}
      </select>
      {#if blockedClassNotes.length > 0}
        <ul>
          Class Options Note
          {#each blockedClassNotes as note}
            <li>{note}</li>
          {/each}
        </ul>
      {/if}
    </div>
    {#if klass !== '' }
      <p><a target="_blank" href="{CLASSES[klass].description_link}">Longer class description</a></p>
      <p>{CLASSES[klass].blurb}</p>
    {/if}
  {/if}

  <!-- exceptional strength -->
  {#if allScoresPicked && race !== '' && klass === 'fighter' && adjustedAbilityScores.str >= 18}
    <h3>Exceptional Strength</h3>
    <p>Fighters with an 18 in strength get to roll for "exceptional strength"; which increases hit probability and damage done when attacking, and it also increases the weight the character is able to carry without penalty for encumbrance, as well as increasing the character's ability to force open doors and similar portals.</p>
    <button on:click={rollExceptionalStrength}>Roll for Exceptional Strength</button>
    {#if exceptionalStrength !== null}
      <span>You rolled a {exceptionalStrength}!</span>
    {/if}
  {/if}

  <!-- spells -->
  {#if allScoresPicked && race !== '' && klass !== '' && !!CLASSES[klass].spell_count && CLASSES[klass].spell_count[1] }
    <h3 id="spells">Spells</h3>
    <p>Congratulations, your class has access to spells at first level. Here are the rules regarding spells: <a on:click={() => hide_rules = !hide_rules} href="#spells">(hide)</a></p>
    <ul class="{hide_rules ? "hide" : ""}">
      {#each RULES.magic.all as rule}
        <li style="font-family: fantasy;">{rule}</li>
      {/each}
      {#each RULES.magic[CLASSES[klass].magic_type] as rule}
        <li style="font-family: fantasy;">{rule}</li>
      {/each}
    </ul>
    {#if CLASSES[klass].magic_type === 'divine' }
      <div>
        At first level, you are entitled to {CLASSES[klass].spell_count[1][1]} first level spell:
        <select bind:value={firstSpell}>
          <option value=""></option>
          {#each CLASSES[klass].allowed_spells as s}
            <option value={s}>{SPELLS[s].name}</option>
          {/each}
        </select>
        {#if SPELLS[firstSpell]}
          <div style="border: 1px solid black; border-radius: 3px; padding: 5px; margin: 5px;">
            <h4 style="text-align: center">{SPELLS[firstSpell].name}</h4>
            <div style="display: flex; justify-content: space-between;">
              <div>
                <p>Level: {SPELLS[firstSpell].level} {SPELLS[firstSpell].reversible ? "(reversible)" : ''}</p>
                <p>Components: {#each SPELLS[firstSpell].components as c}{c}, {/each}</p>
                <p>{#each SPELLS[firstSpell].school as sch}{sch}, {/each}</p>
              </div>
              <p>{SPELLS[firstSpell].desc}</p>
            </div>
          </div>
        {/if}
      </div>
    {/if}
  {/if}

  <!-- alignment and deity-->
  {#if allScoresPicked && race !== '' && klass !== ''}
    <h3>
      Alignment
      <select bind:value={alignment}>
        <option value=""></option>
        {#each allowedAlignments as k}
          <option value={k.key}>{k.name}</option>
        {/each}
      </select>
    </h3>
    <h3>
      Diety
      <select bind:value={deity}>
        <option value=""></option>
        {#each Object.keys(GODS) as deity}
          {#if GODS[deity].alignment === alignment}
            <option value={deity}>{deity} ({GODS[deity].pantheon})</option>
          {/if}
        {/each}
      </select>
    </h3>
  {/if}

  <!-- roll for Natural Psionics-->
  {#if allScoresPicked && race !== '' && klass !== '' && alignment !== '' && deity !== '' && highEnoughMentalScoresForPsionics}
    <h3>
      Roll for Natural Psionics
    </h3>
    <p>You have a high enough mental score to (potentially) qualify for a psionic power! <button>Roll for Psionics</button></p>
  {/if}

  <!-- hit points -->

  <!-- languages -->

  <!-- roll for money -->

  <!-- buy equipment -->

  <!-- roll for height and weight -->

  <!-- roll for age -->

  <!-- roll for maximum age -->

  <!-- roll for previous skill(s) -->

  <!-- time rules: https://bradfordcwalker.substack.com/p/the-subtle-majesty-of-ad-and-d-1st-5b6 -->
  <!-- faction of one: https://rollinbones.substack.com/p/a-faction-of-one -->
</div>
