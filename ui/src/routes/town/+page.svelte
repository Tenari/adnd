<script>
const TERRAINS = ['plain', 'scrub','forest','rough','desert','hills','mountain','marsh'];
const STARTING_SETTLEMENTS = {
  hamlet: {
    key: "hamlet",
    name: "Hamlet",
    pop_min: 100,
    pop_max: 400,
  },
  village: {
    key: "village",
    name: "Village",
    pop_min: 600,
    pop_max: 900,
  },
  town: {
    key: "town",
    name: "Town",
    pop_min: 1500,
    pop_max: 6500,
  },
  city: {
    key: "city",
    name: "City",
    pop_min: 10000,
    pop_max: 60000,
  },
};
const ALL_SETTLEMENTS = {
  ...STARTING_SETTLEMENTS,
  single_dwelling: {
    key: "single_dwelling",
    name: "Single dwelling",
    pop_min: 1,
    pop_max: 12,
  },
  thorp: {
    key: "thorp",
    name: "Thorp",
    pop_min: 20,
    pop_max: 80,
  },
};

const RANDOM_TERRAINS = {
  plain:  [null, 'plain', 'plain', 'plain', 'plain', 'plain', 'plain', 'plain', 'plain', 'plain', 'plain', 'plain', 'scrub', 'forest','rough','desert','hills','mountain','marsh','pond','depression'],
  scrub:  [null, 'plain', 'plain', 'plain', 'scrub', 'scrub', 'scrub', 'scrub', 'scrub', 'scrub', 'scrub', 'scrub', 'forest', 'forest','rough','desert','hills','mountain','marsh','pond','depression'],
  forest: [null, 'plain', 'scrub', 'scrub', 'scrub', 'forest', 'forest', 'forest', 'forest', 'forest', 'forest', 'forest', 'forest', 'forest','forest','rough','hills','mountain','marsh','pond','depression'],
  rough:  [null, 'plain', 'plain', 'scrub', 'scrub', 'forest', 'rough', 'rough', 'rough', 'desert', 'desert', 'hills', 'hills', 'hills','hills','hills','mountain','mountain','marsh','pond','depression'],
  desert: [null, 'plain', 'plain', 'plain', 'scrub', 'scrub', 'rough', 'rough', 'rough', 'desert', 'desert', 'desert', 'desert', 'desert','desert','hills','mountain','mountain','marsh','pond','depression'],
  hills:  [null, 'plain', 'scrub', 'scrub', 'forest', 'forest', 'rough', 'rough', 'desert', 'hills', 'hills', 'hills', 'hills', 'hills','hills','mountain','mountain','marsh','pond','pond','depression'],
  mountain: [null, 'plain', 'scrub', 'forest', 'rough', 'rough', 'desert', 'hills', 'hills', 'hills', 'hills', 'mountain', 'mountain', 'mountain','mountain','mountain','mountain','mountain','mountain','pond','depression'],
  marsh:  [null, 'plain', 'plain', 'scrub', 'scrub', 'forest', 'forest', 'rough', 'hills', 'marsh', 'marsh', 'marsh', 'marsh', 'marsh','marsh','marsh','pond','pond','pond','pond','depression'],
};
function randomIntFromInterval(min, max) { // min and max included
  return Math.floor(Math.random() * (max - min + 1) + min);
}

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

function rollStartingHexTerrain() {
//  if (terrain) return alert("you already rolled");
  const {sum,rolls} = roll("1d8");
  terrain = TERRAINS[sum-1];
  hexMap[center[0]][center[1]] = {terrain, depression: false, pond: false, mountainPass: false, withHills: false, withForest: false};
}

function generateHex(y,x) {
//  if (terrain) return alert("you already rolled");
  const {sum,rolls} = roll("1d20");
  const currentHexType = hexMap[hexToMoveFrom[0]][hexToMoveFrom[1]];
  let nextHex = RANDOM_TERRAINS[currentHexType][sum];
  if (nextHex === 'depression') {
    nextHex = currentHexType;
  }
  hexMap[y][x] = nextHex;
  hexToMoveFrom = null;
}


function rollTypeOfSettlement() {
  const match = rerollLowPopulation ? STARTING_SETTLEMENTS[Object.keys(STARTING_SETTLEMENTS)[roll("1d4").sum-1]] : ALL_SETTLEMENTS[Object.keys(ALL_SETTLEMENTS)[roll("1d6").sum-1]] ;
  startingSettlement = {
    name: match.name,
    population: randomIntFromInterval(match.pop_min, match.pop_max)
  }
}

const center = [2,2];

let hexSize = 1;
let terrain = null;
let settlement = null;
let rerollLowPopulation = true;
let startingSettlement = null;
let hexToMoveFrom = null;
let hexMap = [
  ['invisible',null,null,null],
  ['','','',''],
  ['','','','',''],
  ['','','',''],
  ['invisible','','',''],
];
$: selectableHexes = (()=>{
  if (!hexToMoveFrom) return [];
  let hexes = [];
  const oddRow = hexToMoveFrom[0] % 2 === 1;
  for (let i = Math.max(hexToMoveFrom[0] - 1, 0); i<Math.min(hexMap.length, hexToMoveFrom[0]+2); i++) {
    for (let j = Math.max(hexToMoveFrom[1] - 1, 0); j<Math.min(hexMap[i].length, hexToMoveFrom[1]+2); j++) {
      if (hexMap[i][j] !== '') continue;
      if (i === hexToMoveFrom[0] && j === hexToMoveFrom[1]) continue;
      if (oddRow && j === hexToMoveFrom[1] - 1 && i !== hexToMoveFrom[0]) continue;
      if (!oddRow && j === hexToMoveFrom[1] + 1 && i !== hexToMoveFrom[0]) continue;

      hexes.push([i,j]);
    }
  }
  console.log(hexes);
  return hexes;
})();
</script>

<div class="main-content">
  <h1>Generate your Starting Town</h1>
  <div>
    <label>Hex size (miles):</label>
    <input type="number" bind:value={hexSize} min="1" max="30" />
    <input type="range" bind:value={hexSize} min="1" max="30" />
  </div>
  <button on:click={rollStartingHexTerrain}>Roll for terrain type</button>
  {#if terrain}
    <div style="display: flex;">
      <div>
        <p>Your starting Hex is mostly: {terrain}<p>
        <div class="hex {terrain}"></div>
      </div>
      <div>
        <p><button on:click={rollTypeOfSettlement}>Roll</button> for starting settlement in this hex.</p>
        <p><input type="checkbox" bind:checked={rerollLowPopulation}/> <label>re-roll low population</label> (excludes Single Dwelling and Thorp from "Type of Settlement" table on DMG 173)</p>
        {#if startingSettlement}
          <p>Your starting settlement is a {startingSettlement.name} with a population of {startingSettlement.population}</p>
        {/if}
      </div>
    </div>
    {#if startingSettlement}
      <p>Now let's generate the surrounding area. click a hex to start from, and then click a blank adjacent hex to roll that one's terrain.</p>
      <div class="map">
        {#each hexMap as row, i}
          <div class="hex-row {i % 2 == 1 ? 'even': ''}">
            {#each row as hex, j}
              {#if hexToMoveFrom}
                <div class="hex {selectableHexes.find(a => a[0] == i && a[1] == j) ? 'hoverable' : ''} {hex}" on:click={() => generateHex(i,j)}></div>
              {:else}
                <div class="hex {hex === '' || hex === 'invisible' ? '' : 'hoverable'} {hex}" on:click={() => hexToMoveFrom = [i,j]}></div>
              {/if}
            {/each}
          </div>
        {/each}
      </div>
    {/if}
  {/if}
</div>

<style>
  .map {
    padding-bottom: 50px;
  }
  .hex.hoverable:hover:before {cursor: pointer; border-bottom-color: #0f0;}
  .hex.hoverable:hover {cursor: pointer; background-color: #0f0;}
  .hex.hoverable:hover:after {cursor: pointer; border-top-color: #0f0;}
</style>
