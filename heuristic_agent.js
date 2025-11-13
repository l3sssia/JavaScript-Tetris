// Heuristic evaluation function
function evaluateBoard(board) {
    let aggregateHeight = 0;
    let completeLines = 0;
    let holes = 0;
    let bumpiness = 0;
    let columnHeights = new Array(nx).fill(0);

    // Calculate aggregate height and column heights
    for (let x = 0; x < nx; x++) {
        for (let y = 0; y < ny; y++) {
            if (board[x][y] !== 0) {
                columnHeights[x] = ny - y;
                aggregateHeight += columnHeights[x];
                break;
            }
        }
    }

    // Calculate complete lines
    for (let y = 0; y < ny; y++) {
        var complete = true;
        for (let x = 0; x < nx; x++) {
            if (board[x][y] === 0) {
                complete = false;
                break;
            }
        }
        if (complete)
            completeLines++;
    }

    // Calculate holes
    for (let x = 0; x < nx; x++) {
        let blockFound = false;
        for (let y = 0; y < ny; y++) {
            if (board[x][y] !== 0) {
                blockFound = true;
            } else if (blockFound && board[x][y] === 0) {
                holes++;
            }
        }
    }

    // Calculate bumpiness
    for (let x = 0; x < nx - 1; x++) {
        bumpiness += Math.abs(columnHeights[x] - columnHeights[x + 1]);
    }

    // Combine features into a heuristic score
    return -1 * aggregateHeight + 12 * completeLines - 9 * holes - 1 * bumpiness;
}

// Function to deep copy the blocks array
function copyBlocks(blocks) {
    let new_blocks = [];
    for (let x = 0; x < nx; x++) {
        new_blocks[x] = [];
        for (let y = 0; y < ny; y++) {
            new_blocks[x][y] = blocks[x][y];
        }
    }
    return new_blocks;
}

// Generate all possible moves for the current piece
function getPossibleMoves(piece, board) {
    let moves = [];
    // For each rotation of the piece
    for (let dir = 0; dir < 4; dir++) {
        let new_piece = { ...piece, dir: dir };
        let pieceWidth = getPieceWidth(new_piece);
        // For each horizontal position
        for (let x = 0; x < nx - pieceWidth + 1; x++) {
            new_piece.x = x;
            let y = getDropPosition(new_piece, x, board);
            if (y !== null) {
                new_piece.y = y;
                let new_blocks = copyBlocks(board);
                eachblock(new_piece.type, x, y, new_piece.dir, function (x, y) {
                    if (x >= 0 && x < nx && y >= 0 && y < ny) {
                        new_blocks[x][y] = new_piece.type;
                    }
                });
                moves.push({ piece: Object.assign({}, new_piece), x: x, y: y, board: new_blocks });
            }
        }
    }
    return moves;
}

// Select the best move based on heuristic evaluation
function selectBestMove(piece, board) {
    let moves = getPossibleMoves(piece, board);
    let bestMove = null;
    let bestScore = -Infinity;
    moves.forEach(move => {
        let score = evaluateBoard(move.board);
        if (score > bestScore) {
            bestScore = score;
            bestMove = move;
        }
    });
    return bestMove;
}

// Function to get the drop position of the piece
function getDropPosition(piece, x, board) {
    let y = 0;
    while (!occupied(piece.type, x, y + 1, piece.dir, board)) {
        y++;
    }
    return y;
}

function getPieceWidth(piece) {
    let binaryString = piece.type.blocks[piece.dir].toString(2).padStart(16, '0');
    let columnsWithOnes = [0, 0, 0, 0];
    for (let i = 0; i < 4; i++) {
        let row = binaryString.slice(i * 4, (i + 1) * 4);
        for (let j = 0; j < 4; j++) {
            if (row[j] === '1') {
                columnsWithOnes[j] = 1;
            }
        }
    }
    return columnsWithOnes.reduce((sum, col) => sum + col, 0);
}

function beamSearch(initialBoard, pieces, beamWidth) {
    let beam = [{ board: initialBoard, moves: [], score: evaluateBoard(initialBoard) }];

    for (const piece of pieces) {
        let nextBeam = [];
        for (const node of beam) {
            const possibleMoves = getPossibleMoves(piece, node.board);
            for (const move of possibleMoves) {
                const score = evaluateBoard(move.board);
                nextBeam.push({
                    board: move.board,
                    moves: [...node.moves, move],
                    score: score
                });
            }
        }

        nextBeam.sort((a, b) => b.score - a.score);
        beam = nextBeam.slice(0, beamWidth);
    }

    if (beam.length === 0) {
        return null;
    }

    beam.sort((a, b) => b.score - a.score);
    return beam[0].moves[0];
}


function selectBestMoveBeamSearch(piece, nextPiece) {
    const beamWidth = 100;
    const initialBoard = copyBlocks(blocks);
    const piecesToSearch = [piece, nextPiece];

    const bestMove = beamSearch(initialBoard, piecesToSearch, beamWidth);

    if (bestMove) {
        return bestMove;
    } else {
        return selectBestMove(piece, blocks);
    }
}

function testHeuristicAgent() {
    const numGames = 200;
    let scores = [];
    let rowsCleared = [];

    console.log(`Running ${numGames} games to test heuristic agent`);

    for (let i = 0; i < numGames; i++) {
        play();

        while (playing) {
            agent();
        }

        scores.push(score);
        rowsCleared.push(rows);
        console.log(`Game ${i + 1}: score = ${score}, rows = ${rows}`);
    }

    scores.sort((a, b) => a - b);
    rowsCleared.sort((a, b) => a - b);

    const meanScore = scores.reduce((a, b) => a + b, 0) / scores.length;
    const meanRows = rowsCleared.reduce((a, b) => a + b, 0) / rowsCleared.length;

    const medianScore = scores.length % 2 === 0 ?
        (scores[scores.length / 2 - 1] + scores[scores.length / 2]) / 2 :
        scores[Math.floor(scores.length / 2)];

    const medianRows = rowsCleared.length % 2 === 0 ?
        (rowsCleared[rowsCleared.length / 2 - 1] + rowsCleared[rowsCleared.length / 2]) / 2 :
        rowsCleared[Math.floor(rowsCleared.length / 2)];

    const message = `
Test results (${numGames} games):
Median score: ${medianScore}
Median rows cleared: ${medianRows}
Mean score: ${meanScore}
Mean rows cleared: ${meanRows}
    `;
    alert(message);
    console.log(message);
}


