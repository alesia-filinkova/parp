module Main where

import Types

import Descriptions
  ( clues,
    describePerson,
    dialogues,
    hints,
    lockedObjects,
    objectLocations,
    puzzles,
    roomDescription,
    dialogueNotes
  )

import Control.Monad (forever)
import Data.Char (toLower)
import Data.List
import Data.Map (Map)
import Data.Map qualified as Map
import System.IO (hFlush, stdout)
import System.Random (randomRIO)

neighbors :: Map Room [Room]
neighbors =
  Map.fromList
    [ (Lobby, [Hallway]),
      (Room101, [Hallway]),
      (Room102, [Hallway]),
      (Room103, [Hallway]),
      (Room104, [Hallway]),
      (AdministratorRoom, [Hallway]),
      (Hallway, [Lobby, Room101, Room102, Room103, Room104, AdministratorRoom, Office]),
      (Office, [Hallway, Basement]),
      (Basement, [Office])
    ]

generateKeyLocations :: IO (Map Room [String])
generateKeyLocations = do
  let possibleRooms = [Hallway, Room102, Room103, Room104]
  r1 <- randomRoom possibleRooms
  r2 <- randomRoom (filter (/= r1) possibleRooms)
  let keyList =
        [ (Office, ["small_key"]),
          (r1, ["old_key"]),
          (r2, ["room_key"])
        ]
  return $ Map.fromListWith (++) keyList

randomRoom :: [Room] -> IO Room
randomRoom rooms = do
  idx <- randomRIO (0, length rooms - 1)
  return (rooms !! idx)


peopleInRoom :: Map Room [Person]
peopleInRoom =
  Map.fromList
    [ (Lobby, [Eleanor]),
      (Hallway, [Wilson]),
      (Room101, [Livingston])
    ]


askPerson :: Room -> Person -> String
askPerson room person =
  let peopleHere = Map.findWithDefault [] room peopleInRoom
   in if person `elem` peopleHere
        then case Map.lookup person dialogues of
          Just qs -> "You can ask:\n" ++ unlines (zipWith (\i (q, _) -> show i ++ ". " ++ q) [1 ..] qs)
          Nothing -> "This person doesn't want to talk."
        else "There is no such person here."

askQuestions :: Person -> [(Question, Answer)] -> GameState -> IO GameState
askQuestions person qaList state = loop filteredQAs state
  where
    prevQs = [q | (p, q) <- askedQuestions state, p == person]
    filteredQAs = filter (\(q, _) -> q `notElem` prevQs) qaList

    loop [] s = do
      putStrLn "No more questions."
      return s
    loop qa s = do
      putStrLn "\nAvailable questions:"
      mapM_ (\(i, (q, _)) -> putStrLn $ show i ++ ". " ++ q) (zip [1 ..] qa)
      putStrLn "Enter the number of the question you want to ask (or 0 to stop):"
      putStr "> "
      hFlush stdout
      choiceStr <- getLine
      case reads choiceStr of
        [(0, "")] -> do
          putStrLn "You ended the conversation."
          return s
        [(n, "")] | n >= 1 && n <= length qa -> do
          let (question, answer) = qa !! (n - 1)
          putStrLn ("\nAnswer: " ++ answer)
          let newAsked = askedQuestions s ++ [(person, question)]
              newNote = Map.findWithDefault ("You asked " ++ show person ++ " about: " ++ question) (person, question) dialogueNotes
              newState = s {askedQuestions = newAsked, questionNotes = questionNotes s ++ [newNote]}
              qa' = take (n - 1) qa ++ drop n qa
          loop qa' newState
        _ -> do
          putStrLn "Invalid choice."
          loop qa s

describePeople :: Room -> String
describePeople room =
  let people = Map.findWithDefault [] room peopleInRoom
   in unlines (map describePerson people)

main :: IO ()
main = do
  putStrLn "Welcome to the Blackwood Hotel!"
  putStrLn "Type 'help' for list of available commands."
  keysMap <- generateKeyLocations
  gameLoop (initialState keysMap)

initialState :: Map Room [String] -> GameState
initialState keyLocs =
  GameState
    { currentRoom = Lobby,
      foundHints = [],
      foundKeys = [],
      foundClues = [],
      solvedPuzzles = [],
      openedObjects = [],
      askedQuestions = [],
      questionNotes = [],
      keyLocations = keyLocs
    }

gameLoop :: GameState -> IO ()
gameLoop state = do
  putStr "> "
  hFlush stdout
  command <- getLine
  case words command of
    ["ask", personStr] ->
      case reads personStr of
        [(person, "")] ->
          let peopleHere = Map.findWithDefault [] (currentRoom state) peopleInRoom
           in if person `elem` peopleHere
                then case Map.lookup person dialogues of
                  Just qaList -> do
                    newState <- askQuestions person qaList state
                    gameLoop newState
                  Nothing -> do
                    putStrLn "You don't have questions to ask."
                    gameLoop state
                else do
                  putStrLn "There is no such person here."
                  gameLoop state
        _ -> do
          putStrLn "Unknown person."
          gameLoop state
    _ -> do
      let (newState, output) = handleCommand command state
      putStrLn output
      if output == "Goodbye!"
        then return ()
        else gameLoop newState

handleCommand :: String -> GameState -> (GameState, String)
handleCommand input state =
  case words input of
    ["move", roomStr] -> moveToRoom roomStr state
    ["search"] -> search state
    ["solve", attempt] -> solve attempt state
    ["current", "location"] -> currentLocation state
    ["use", key, target] ->
      use key target state
    ["inventory"] ->
      inventory state
    ["information"] ->
      information state
    ["accuse", suspect] ->
      accuse suspect state
    ["help"] -> (state, helpMessage)
    ["quit"] -> (state, "Goodbye!")
    _ -> (state, "Unknown command. Use: move <RoomName>, search, ask <PersonName> or quit")

search :: GameState -> (GameState, String)
search state =
  let room = currentRoom state
      hintsInRoom = Map.findWithDefault [] room hints
      keysInRoom = Map.findWithDefault [] room (keyLocations state)
      allCluesInRoom = Map.findWithDefault [] room clues
      puzzleInRoom = Map.lookup room puzzles

      cluesInRoom = if room `elem` solvedPuzzles state then allCluesInRoom else []

      newHints = filter (`notElem` foundHints state) hintsInRoom
      newKeys = filter (`notElem` foundKeys state) keysInRoom
      newClues = filter (`notElem` foundClues state) cluesInRoom
      newPuzzle = case puzzleInRoom of
        Just (desc, _) -> if room `elem` solvedPuzzles state then Nothing else Just desc
        Nothing -> Nothing

      message =
        if null newHints && null newKeys && null newClues && newPuzzle == Nothing
          then "There's nothing else interesting here."
          else
            unlines $
              map ("Hint: " ++) newHints
                ++ map ("You found a key: " ++) newKeys
                ++ map ("You found a clue: " ++) newClues
                ++ maybe [] (\desc -> ["You discovered a puzzle: " ++ desc]) newPuzzle

      newState =
        state
          { foundHints = foundHints state ++ newHints,
            foundKeys = foundKeys state ++ newKeys,
            foundClues = foundClues state ++ newClues
          }
   in (newState, message)

moveToRoom :: String -> GameState -> (GameState, String)
moveToRoom roomStr state =
  case reads roomStr of
    [(room, "")] ->
      let adjacent = Map.findWithDefault [] (currentRoom state) neighbors
       in if room `elem` adjacent
            then
              let roomName = show room
                  isLocked =
                    roomName `Map.member` lockedObjects
                      && not (roomName `elem` openedObjects state)
               in if isLocked
                    then (state, "The door to " ++ roomName ++ " is locked.")
                    else
                      let newState = state {currentRoom = room}
                          desc =
                            "\nYou are in: "
                              ++ roomName
                              ++ "\n"
                              ++ roomDescription room
                              ++ "\n"
                              ++ describePeople room
                              ++ "\n"
                              ++ "From here you can go to: "
                              ++ show (Map.findWithDefault [] room neighbors)
                       in (newState, desc)
            else (state, "You can't go there from here.")
    _ -> (state, "Unknown room.")

solve :: String -> GameState -> (GameState, String)
solve attempt state =
  let room = currentRoom state
   in case Map.lookup room puzzles of
        Just (_, correctAnswer) ->
          if attempt == correctAnswer && room `notElem` solvedPuzzles state
            then
              let newState = state {solvedPuzzles = room : solvedPuzzles state}
               in (newState, "You solved the riddle! Now you can look for clues.")
            else
              (state, "Wrong answer. Try again.")
        Nothing -> (state, "There is no puzzle to solve here.")

currentLocation :: GameState -> (GameState, String)
currentLocation state =
  let room = currentRoom state
      exits = Map.findWithDefault [] room neighbors
      people = Map.findWithDefault [] room peopleInRoom
      peopleDesc =
        if null people
          then ""
          else "\nPeople here:\n" ++ unlines (map describePerson people)
   in ( state,
        "Current location: "
          ++ show room
          ++ "\n"
          ++ roomDescription room
          ++ "\n"
          ++ peopleDesc
          ++ "\nExits: "
          ++ show exits
      )


use :: String -> String -> GameState -> (GameState, String)
use key target state
  | key `notElem` foundKeys state =
      (state, "You don't have such an item.")
  | not (Map.member target lockedObjects) =
      (state, "This item cannot be used here.")
  | Map.findWithDefault "" target lockedObjects /= key =
      (state, "This key doesn't fit here.")
  | target `elem` openedObjects state =
      (state, "This is already open.")
  | currentRoom state /= Map.findWithDefault Lobby target objectLocations =
      (state, "The target is not in this room.")
  | otherwise =
      let newState = state {openedObjects = target : openedObjects state}
       in (newState, "You used " ++ key ++ " and opened " ++ target ++ ".")

inventory :: GameState -> (GameState, String)
inventory state =
  let keys = foundKeys state
      clues = foundClues state
      items = keys ++ clues
      itemsList =
        if null items
          then "You have no items."
          else "Your items:\n" ++ unlines (map ("- " ++) items)
   in (state, itemsList)

information :: GameState -> (GameState, String)
information state =
  let hints = foundHints state
      clueInfo = foundClues state
      questions = map (\(p, q) -> "- Asked " ++ show p ++ ": " ++ q) (askedQuestions state)
      allInfo =
        "You know that:\n- Eleanor is Blackwood's subordinate\n"
          ++ unlines (map ("- " ++) (hints ++ clueInfo ++ questionNotes state))
   in (state, allInfo)

accuse :: String -> GameState -> (GameState, String)
accuse suspect state
  | suspect == "wilson"
      && "Blackwood's body with a bullet next to a gun." `elem` foundClues state
      && "A cabinet full of money and hotel documents." `elem` foundClues state =
      (state, "You solved the case! Wilson is under arrest.\nHe killed Blackwood for his money and tried to frame Livingston.\n\nThe game is over. Please enter the \"quit\" command.")
  | otherwise =
      (state, "You don't have enough evidence or you chose the wrong suspect.")

helpMessage :: String
helpMessage =
  unlines
    [ "Available commands:",
      "  move <Room>         - Move to another room",
      "  search              - Search the current room for clues, hints and items",
      "  solve <answer>      - Attempt to solve a puzzle in current room",
      "  ask <Person>        - Talk to a person in current room",
      "  use <Key> <Target>  - Use a key to unlock something",
      "  inventory           - View items you have collected",
      "  information         - View what you know about the case",
      "  accuse <Person>     - Accuse someone of the crime",
      "  current location    - Show your current location and possible exits",
      "  help                - Show this help message",
      "  quit                - Quit the game",
      "Note: Room and Person names are case-sensitive!"
    ]
