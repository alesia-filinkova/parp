module Main where

import Control.Monad (forever)
import Data.List
import Data.Map (Map)
import Data.Map qualified as Map
import System.IO (hFlush, stdout)
import System.Random (randomRIO)
import Data.Char (toLower)

data Room
  = Lobby
  | Hallway
  | Room101
  | Room102
  | Room103
  | Room104
  | AdministratorRoom
  | Basement
  | Office
  deriving (Eq, Ord, Show, Read, Enum, Bounded)

data Person = Wilson | Livingston | Eleanor
  deriving (Eq, Ord, Show, Read)

data GameState = GameState
  { currentRoom :: Room,
    foundHints :: [String],
    foundKeys :: [String],
    foundClues :: [String],
    solvedPuzzles :: [Room],
    openedObjects :: [String],
    askedQuestions :: [(Person, Question)],
    questionNotes :: [String],
    keyLocations :: Map Room [String]
  }
  deriving (Show)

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

hints :: Map Room [String]
hints =
  Map.fromList
    [ (Lobby, ["There's an inscription on the wall: \"The left path is the path to truth.\""]),
      (Room103, ["Note: \"The rhythm of the waves: up_down_up.\""]),
      (Hallway, ["Note: The colors written on it are red_blue_green."]),
      (Room101, ["Documents about the completed transaction."]),
      (Office, ["There is a painting with the date 1937.", "A note about money in the basement.", "A torn note about checking the basement."])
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

clues :: Map Room [String]
clues =
  Map.fromList
    [ (AdministratorRoom, ["A cabinet full of money and hotel documents."]),
      (Room101, ["A bloody handkerchief found under the bed."]),
      (Basement, ["Blackwood's body with a bullet next to a gun."]),
      (Office, ["Livingston's business card in a drawer."])
    ]

puzzles :: Map Room (String, String)
puzzles =
  Map.fromList
    [ (Office, ("Bookshelf puzzle to move books.", "left")),
      (AdministratorRoom, ("Three levers puzzle.", "up_down_up")),
      (Room101, ("Paintings arrangement puzzle.", "red_blue_green")),
      (Basement, ("Enter the code to open safe", "1937"))
    ]

roomDescription :: Room -> String
roomDescription Lobby = "You are in the lobby of an old hotel. Dusty carpets and the smell of dampness create an oppressive atmosphere."
roomDescription Hallway = "A long, dimly lit hallway. As you step forward, the occasional creaking of old floorboards breaks the silence."
roomDescription Room103 = "There is an antique desk in the room. It's fully covered in a thick layer of dust."
roomDescription Room102 = "The room is covered in dust, as if no one had been there for years."
roomDescription AdministratorRoom = "The old portrait on the wall gives you a strange feeling that you are being watched."
roomDescription Room101 = "The window overlooks an overgrown garden. There is an antique wardrobe in the room, locked with a key."
roomDescription Room104 = "A dim light filters through the heavy curtains.The room is rife with a strong smell of smoked tobacco.Someone had to have been here recently."
roomDescription Office = "The whole room is in chaos - almost if a tornado came through.You step through pages upon pages of documents, all evenly scattered on the floor.Most drawers, cupboards, and boxes were emptied, with their contents carelessly thrown out.Blackwood's chair was tipped over and thrown in the corner.Something bad happened here.Either someone tried to find something valuable, or there was a violent fight."
roomDescription Basement = "The basement is pitch black.You can smell a strong stench of mold.There's something unnerving about it,You feel uneasy and anxious.Almost as if there's someone watching you from the dark corners of the room."

peopleInRoom :: Map Room [Person]
peopleInRoom =
  Map.fromList
    [ (Lobby, [Eleanor]),
      (Hallway, [Wilson]),
      (Room101, [Livingston])
    ]

describePerson :: Person -> String
describePerson Wilson = "You see Wilson – the hotel administrator. Maybe he knows something?"
describePerson Livingston = "This is Richard Livingston, an influential financier. He is clearly not excited about your visit."
describePerson Eleanor = "You meet Eleanor Price, the one who called you to investigate Blackwood's disappearance. She looks worried."

type Question = String

type Answer = String

dialogues :: Map Person [(Question, Answer)]
dialogues =
  Map.fromList
    [ ( Wilson,
        [ ("Where were you the day Blackwood went missing?", "I was here at the hotel all evening."),
          ("Did you see anyone that evening?", "Yes, Livingston passed by at about nine o'clock in the evening. He must have been returning to his room. He lives in room 101."),
          ("Are you sure it was Livingston?", "Yes, there was another man staying that day. He stayed in room 104, which is opposite to my room just by the entrance to the corridor. He was much taller and fatter than Livingston. There's no way I'd confuse them."),
          ("So where is this man now?", "He checked out and left the next day as soon as the rain stopped. He said he was heading to a neighboring town. It started pouring again right after he left though. I assume he didn't make it and had to stay another night elsewhere."),
          ("What was your relationship with Blackwood?", "I... just worked for him. There's nothing more I can say.")
        ]
      ),
      ( Livingston,
        [ ("Where were you the day Blackwood went missing?", "I was not at the hotel. I had meetings to attend in another city."),
          ("Did you know Blackwood?", "Of course, he was my business partner at one time, but it wasn't anything serious. Just a couple deals here and there."),
          ("The administrator says he saw you around nine in the evening.", "What? He's surely mistaken. I assume he confused me with someone else."),
          ("What is your relationship with Wilson?", "Nothing more than cordial. We crossed paths a couple of times when I stayed here and exchanged a couple of words. Don't really know the man to be honest.")
        ]
      ),
      ( Eleanor,
        [ ("Did you know Blackwood well?", "Of course! We met when we were just kids. Years ago, when he inherited this hotel from his grandparents, he asked me to help him run it. That's why I'm here."),
          ("Where were you the day Blackwood went missing?", "Two days before it happened, my mother got very sick. She lives alone in another city so I had to be there quick. Nonetheless, he called me right before his mysterious disappearance. He wanted to tell me something very important. He seemed distressed. Unfortunately, our call got cut off for an unknown reason. I tried calling him back several times, but his number kept going straight to voicemail."),
          ("Do you know where his papers or notes might be?", "Well, he has a big safe in the basement. I guess that's where he stored all his important documents."),
          ("Who else could have known about this safe?", "I don’t know... I'm pretty sure he never shared this with anybody. He would have to have incredible trust in you to tell you that. I'm not even fully sure what might be hiding there.")
        ]
      )
    ]

dialogueNotes :: Map (Person, Question) String
dialogueNotes =
  Map.fromList
    [ ((Wilson, "Where were you the day Blackwood went missing?"), "Wilson was at the hotel all evening yesterday."),
      ((Wilson, "Did you see anyone that evening?"), "Wilson saw Livingston around 9 p.m. heading to room 101."),
      ((Wilson, "Are you sure it was Livingston?"), "Wilson insists that he could not have confused Livingston with another guest from Room 104."),
      ((Wilson, "So where is this man now?"), "The unknown person from room 104 left in the morning after the rain, heading to a neighboring town."),
      ((Wilson, "What was your relationship with Blackwood?"), "Wilson claims he was simply working for Blackwood, but his reaction seems suspicious."),
      ((Livingston, "Where were you the day Blackwood went missing?"), "Livingston claims he was not at the hotel because he was at a meeting in another city."),
      ((Livingston, "Did you know Blackwood?"), "Livingstone says he had encountered Blackwood at various business meetings, but they never had a serious venture together."),
      ((Livingston, "The administrator says he saw you around nine in the evening."), "Livingston denies being at the hotel that evening. He claims Wilson was mistaken."),
      ((Livingston, "What is your relationship with Wilson?"), "Livingston claims he had little contact with Wilson other than occasional meetings at the hotel."),
      ((Eleanor, "Did you know Blackwood well?"), "Eleanor says she and Blackwood were childhood friends. She helps him run the hotel."),
      ((Eleanor, "Where were you the day Blackwood went missing?"), "Eleanor says that two days before Blackwood's disappearance, she left to care for her sick mother in another city and returned a week later."),
      ((Eleanor, "Do you know where his papers or notes might be?"), "Eleanor reveals that Blackwood had a safe in the basement where he kept important documents."),
      ((Eleanor, "Who else could have known about this safe?"), "Eleanor isn't sure, but if Blackwood told someone about the safe, it means he trusted that person very much.")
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
    ["move", roomStr] ->
      case reads roomStr of
        [(room, "")] ->
          if room `elem` Map.findWithDefault [] (currentRoom state) neighbors
            then
              let roomName = show room
                  isLocked = roomName `Map.member` lockedObjects
                             && not (roomName `elem` openedObjects state)
              in if isLocked
                    then (state, "The door to " ++ roomName ++ " is locked.")
                    else
                      let newState = state {currentRoom = room}
                          desc = "\nYou are in: "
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

lockedObjects :: Map String String
lockedObjects =
  Map.fromList
    [ ("Basement", "old_key"),
      ("desk_drawer", "small_key"),
      ("AdministratorRoom", "room_key")
    ]

objectLocations :: Map String Room
objectLocations =
  Map.fromList
    [ ("Basement", Office),
      ("desk_drawer", Office),
      ("AdministratorRoom", Hallway)
    ]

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
