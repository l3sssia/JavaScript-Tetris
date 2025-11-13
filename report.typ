#import "template.typ": *

#show: project.with(
  title: "Advanced Algorithms and Data Structures",
  authors: ((
    name: "Olesia Mutaeva", 
    postal: "omutaeva@constructor.university"),
    ),
  date: "Fall 2025",
)

== Part 1. Explore the code and fix bugs

=== First try

#image("img/no-last.png")

#numbered_code[
```javascript
// Generate all possible moves for the current piece
function getPossibleMoves(piece) {
    let moves = [];
    // For each rotation of the piece
    for (let dir = 0; dir < 4; dir++) {
        piece.dir = dir;
        // For each horizontal position
        for (let x = 0; x < nx - piece.type.size; x++) {
            let y = getDropPosition(piece, x);
            let new_blocks = copyBlocks(blocks);
            eachblock(piece.type, x, y, piece.dir, function(x, y) {
                new_blocks[x][y] = piece.type;
            });
            moves.push({piece: piece, x: x, y: y, board: new_blocks});
        }
    }
    return moves;
}

```
]

In the line #8 the agent has 2 problems:
+ The last row is not being considered (must change the condition to `x < nx - piece.type.size + 1`)
+ The piece size is being defined as maximum size in height and width. For example, the `i` piece is considered as 4x4 block, while it takes only 1 column placed vertically. 

Fixing these problems by adding a size for each rotation led to an error:

#image("img/uncaught.png")

Fix:
+ Make pieces aligned to the top-left corner:
#code[
```js
const i = { size: [4, 1, 4, 1], blocks: [0xF000, 0x8888, 0xF000, 0x8888], color: 'cyan' };
const j = { size: [2, 3, 2, 3], blocks: [0x44C0, 0x8E00, 0xC880, 0xE200], color: 'blue' };
const l = { size: [2, 3, 2, 3], blocks: [0x88C0, 0xE800, 0xC440, 0x2E00], color: 'orange' };
const o = { size: [2, 2, 2, 2], blocks: [0xCC00, 0xCC00, 0xCC00, 0xCC00], color: 'yellow' };
const s = { size: [3, 2, 3, 2], blocks: [0x6C00, 0x8C40, 0x6C00, 0x8C40], color: 'green' };
const z = { size: [3, 2, 3, 2], blocks: [0xC600, 0x4C80, 0xC600, 0x4C80], color: 'red' };
const t = { size: [3, 2, 3, 2], blocks: [0x0E40, 0x4C40, 0x4E00, 0x8C80], color: 'purple' };
```
]

After that, an overlap of pieces happened:

#image("img/overlap.png")

After looking at the code I found that 
+ `x`, `y`, values were not copied to the piece 
+ In the line elimination code, when `y == 0`, `null` was being set instead of `0`, which caused problems when checking for occupied cells.
+ In process of dropping the piece, it was not actually copied to the board.

Fixes:

#table(columns:2)[][Corrected line elimination][
#numbered_code[

```js
function removeLine(n) {
    var x, y;
    for (y = n; y >= 0; --y) {
        for (x = 0; x < nx; ++x)
            setBlock(x, y, (y == 0) ? null : getBlock(x, y - 1));
    }
}
```
]
][

#numbered_code[
```js
function removeLine(n) {
    var x, y;
    for (y = n; y >= 0; --y) {
        for (x = 0; x < nx; ++x)
            setBlock(x, y, (y == 0) ? 0 : getBlock(x, y - 1));
    }
}
```
]
]


#table(columns: 2)[][
Corrected piece insertion:][
#numbered_code[
```js
moves.push({piece: piece, x: x, y: y, board: new_blocks});
```
]][

#numbered_code[
```js
moves.push({piece: Object.assign({}, new_piece), x: x, y: y, board: new_blocks});
```
]
]


== Part 2. Improve the current heuristic agent, adding new features and tuning the weights

After trying to change the heuristic weights, I obtained better results than without the fixes:

#image("img/good.png")

And I've added tests to observe the average score over multiple games:

#image("img/test.png")

Then I've tried to implement beam search, but it didn't play the teris that well as expected. It turned out that in heuristic evaluation function the `x` and `y` coordinates were actually mixed up: 

#table(columns: 2)[][
Corrected version][
#numbered_code[
```js
for (let y = 0; y < ny; y++) {
    for (let x = 0; x < nx; x++) {
        if (board[x][y] !== 0) {
            columnHeights[x] = ny - y;
            aggregateHeight += columnHeights[x];
            break;
        }
    }
}
```
]
][
#numbered_code[
```js
for (let x = 0; x < nx; x++) {
    for (let y = 0; y < ny; y++) {
        if (board[x][y] !== 0) {
            columnHeights[x] = ny - y;
            aggregateHeight += columnHeights[x];
            break;
        }
    }
}
```
]
]

=== Second try

#image("img/fixed.png")

Introducing the correct column heights calculation improved the agent results significantly, even without adding new features or improving the algorithm.

#code[
```js
return -1 * aggregateHeight + 12 * completeLines - 9 * holes - 1 * bumpiness;
```
]

== Part 3. A new agent with Beam search

I've added a flag to indicate whether the Beam Search feature active or not. Also I had to pass the board state to the existing functions to be able to simulate future moves without changing the actual game state.

#image("img/finally.png")
