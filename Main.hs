module Main where

import Data.List (intercalate)

type Holes = [Int]
type Board = (Holes, Holes, Int, Int)
-- (player1 holes, player2 holes, player1 box, player2 box)

data Player = Player1 | Player2 deriving (Eq, Show)

initialBoard :: Board
initialBoard = (replicate 6 4, replicate 6 4, 0, 0)

testBoard1 :: Board
testBoard1 = ([4,4,4,4,4,4], [4,4,4,4,4,4], 0, 0)

testBoardExtraTurn :: Board
testBoardExtraTurn = ([4,0,0,0,0,0], [4,4,4,4,4,4], 0, 0)

testBoardCapture :: Board
testBoardCapture = ([0,0,1,0,0,0], [0,0,5,0,0,0], 0, 0)

testOpponentBox :: Board
testOpponentBox = ([10,0,0,0,0,0], [4,4,4,4,4,4], 0, 0)

testFullLap :: Board
testFullLap = ([14,0,0,0,0,0], [4,4,4,4,4,4], 0, 0)

testExtraTurn :: Board
testExtraTurn = ([7,0,0,0,0,0], [4,4,4,4,4,4], 0, 0)

testCapture2 :: Board
testCapture2 = ([0,0,2,0,0,0], [0,0,0,5,0,0], 0, 0)

main :: IO ()
main = do
    putStrLn "Select the first player: User 1 or User 2"
    first <- getLine
    let startPlayer =
            case first of
                "User 1" -> Player1
                "1"      -> Player1
                "User 2" -> Player2
                "2"      -> Player2
                _        -> Player1
    gameLoop initialBoard startPlayer

gameLoop :: Board -> Player -> IO ()
gameLoop board player = do
    printBoard board
    if gameOver board
        then endGame board
        else do
            putStrLn $ show player ++ " Enter hole number:"
            input <- getLine
            let hole = read input :: Int
            if not (validMove board player hole)
                then do
                    putStrLn "Invalid move. Try again."
                    gameLoop board player
                else do
                    let (newBoard, samePlayer) = applyMove board player hole
                    if samePlayer
                        then do
                            putStrLn $ show player ++ " gets another turn."
                            gameLoop newBoard player
                        else gameLoop newBoard (nextPlayer player)

nextPlayer :: Player -> Player
nextPlayer Player1 = Player2
nextPlayer Player2 = Player1

validMove :: Board -> Player -> Int -> Bool
validMove (p1, p2, _, _) Player1 h =
    h >= 1 && h <= 6 && p1 !! (h - 1) > 0
validMove (p1, p2, _, _) Player2 h =
    h >= 1 && h <= 6 && p2 !! (h - 1) > 0

printBoard :: Board -> IO ()
printBoard (p1, p2, b1, b2) = do
    putStrLn ""
    putStrLn "                GAME MANGALA"
    putStrLn "           Holes: 6  5  4  3  2  1"
    putStrLn $ "P2 Box: " ++ show b2 ++ "     " ++ formatRow (reverse p2)
    putStrLn $ "P1 Box: " ++ show b1 ++ "     " ++ formatRow p1
    putStrLn "           Holes: 1  2  3  4  5  6"
    putStrLn ""

formatRow :: [Int] -> String
formatRow xs = intercalate " | " (map show xs)

applyMove :: Board -> Player -> Int -> (Board, Bool)
applyMove board player hole =
    let (track, ownBoxIndex) = boardToTrack board player
        idx = hole - 1
        stones = track !! idx
        trackCleared = replaceAt idx 0 track

        (trackAfterFirst, startPos, remaining) =
            if stones == 1
                then (trackCleared, idx + 1, 1)
                else (replaceAt idx 1 trackCleared, idx + 1, stones - 1)

        landingPos = landingIndex startPos remaining
        wasEmptyBeforeLastStone =
            landingPos >= 0 &&
            landingPos <= 5 &&
            trackAfterFirst !! landingPos == 0

        (finalTrack, lastPos) = sow player trackAfterFirst startPos remaining
        extraTurn = lastPos == ownBoxIndex
        capturedTrack = applyCapture player finalTrack lastPos wasEmptyBeforeLastStone
        newBoard = trackToBoard capturedTrack player
        finalBoard = collectRemainingIfGameOver newBoard
    in (finalBoard, extraTurn && not (gameOver finalBoard))

boardToTrack :: Board -> Player -> ([Int], Int)
boardToTrack (p1, p2, b1, b2) Player1 =
    (p1 ++ [b1] ++ p2 ++ [b2], 6)

boardToTrack (p1, p2, b1, b2) Player2 =
    (p2 ++ [b2] ++ p1 ++ [b1], 6)

trackToBoard :: [Int] -> Player -> Board
trackToBoard track Player1 =
    let p1 = take 6 track
        b1 = track !! 6
        p2 = take 6 (drop 7 track)
        b2 = track !! 13
    in (p1, p2, b1, b2)

trackToBoard track Player2 =
    let p2 = take 6 track
        b2 = track !! 6
        p1 = take 6 (drop 7 track)
        b1 = track !! 13
    in (p1, p2, b1, b2)

sow :: Player -> [Int] -> Int -> Int -> ([Int], Int)
sow _ track pos 0 = (track, previousValidPos pos)
sow player track pos stones =
    let realPos = pos `mod` 14
    in if realPos == 13
          then sow player track (realPos + 1) stones
          else
              let newTrack = replaceAt realPos ((track !! realPos) + 1) track
              in sow player newTrack (realPos + 1) (stones - 1)

landingIndex :: Int -> Int -> Int
landingIndex _ 0 = -1
landingIndex start stones = go start stones
  where
    go pos 1 =
        let realPos = pos `mod` 14
        in if realPos == 13 then go (realPos + 1) 1 else realPos
    go pos n =
        let realPos = pos `mod` 14
        in if realPos == 13
              then go (realPos + 1) n
              else go (realPos + 1) (n - 1)

previousValidPos :: Int -> Int
previousValidPos pos =
    let p = (pos - 1) `mod` 14
    in if p == 13 then 12 else p

applyCapture :: Player -> [Int] -> Int -> Bool -> [Int]
applyCapture _ track lastPos wasEmptyBeforeLastStone
    | lastPos < 0 || lastPos > 13 = track
    | lastPos == 6 = track
    | lastPos == 13 = track
    | not (isOwnHoleForPlayer lastPos) = track
    | not wasEmptyBeforeLastStone = track
    | track !! lastPos /= 1 = track
    | track !! opposite == 0 = track
    | otherwise =
        let captured = track !! opposite + 1
            ownBox = 6
            t1 = replaceAt lastPos 0 track
            t2 = replaceAt opposite 0 t1
            t3 = replaceAt ownBox ((t2 !! ownBox) + captured) t2
        in t3
  where
    opposite = 12 - lastPos

replaceAt :: Int -> a -> [a] -> [a]
replaceAt i val xs =
    take i xs ++ [val] ++ drop (i + 1) xs

gameOver :: Board -> Bool
gameOver (p1, p2, _, _) = all (== 0) p1 || all (== 0) p2

isOwnHoleForPlayer :: Int -> Bool
isOwnHoleForPlayer pos = pos >= 0 && pos <= 5

collectRemainingIfGameOver :: Board -> Board
collectRemainingIfGameOver (p1, p2, b1, b2)
    | all (== 0) p1 = (replicate 6 0, replicate 6 0, b1, b2 + sum p2)
    | all (== 0) p2 = (replicate 6 0, replicate 6 0, b1 + sum p1, b2)
    | otherwise = (p1, p2, b1, b2)

endGame :: Board -> IO ()
endGame (p1, p2, b1, b2) = do
    putStrLn ""
    putStrLn "Game Over!"
    putStrLn $ "Player 1 box stones: " ++ show b1
    putStrLn $ "Player 2 box stones: " ++ show b2
    if b1 > b2
        then putStrLn "Winner: Player 1"
        else if b2 > b1
            then putStrLn "Winner: Player 2"
            else putStrLn "Draw!"