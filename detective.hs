module Main where

import Control.Monad (forever)
import Data.Map (Map)
import Data.Map qualified as Map
import System.IO (hFlush, stdout)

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

neighbors :: Map Room [Room]
neighbors =
  Map.fromList
    [ (Lobby, [Hallway]),
      (Hallway, [Lobby, Room101, Room102, Room103, Room104, AdministratorRoom, Office]),
      (Office, [Hallway, Basement])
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
dialogues = Map.fromList
  [ (Wilson,
      [ ("Where were you the day Blackwood went missing?", "I was here at the hotel all evening.")
      , ("Did you see anyone that evening?", "Yes, Livingston passed by at about nine o'clock in the evening. He must have been returning to his room. He lives in room 101.")
      , ("Are you sure it was Livingston?", "Yes, there was another man staying that day. He stayed in room 104, which is opposite to my room just by the entrance to the corridor. He was much taller and fatter than Livingston. There's no way I'd confuse them.")
      , ("So where is this man now?", "He checked out and left the next day as soon as the rain stopped. He said he was heading to a neighboring town. It started pouring again right after he left though. I assume he didn't make it and had to stay another night elsewhere.")
      , ("What was your relationship with Blackwood?", "I... just worked for him. There's nothing more I can say.")
      ]
    )
  , (Livingston,
      [ ("Where were you the day Blackwood went missing?", "I was not at the hotel. I had meetings to attend in another city.")
      , ("Did you know Blackwood?", "Of course, he was my business partner at one time, but it wasn't anything serious. Just a couple deals here and there.")
      , ("The administrator says he saw you around nine in the evening.", "What? He's surely mistaken. I assume he confused me with someone else.")
      , ("What is your relationship with Wilson?", "Nothing more than cordial. We crossed paths a couple of times when I stayed here and exchanged a couple of words. Don't really know the man to be honest.")
      ]
    )
  , (Eleanor,
      [ ("Did you know Blackwood well?", "Of course! We met when we were just kids. Years ago, when he inherited this hotel from his grandparents, he asked me to help him run it. That's why I'm here.")
      , ("Where were you the day Blackwood went missing?", "Two days before it happened, my mother got very sick. She lives alone in another city so I had to be there quick. Nonetheless, he called me right before his mysterious disappearance. He wanted to tell me something very important. He seemed distressed. Unfortunately, our call got cut off for an unknown reason. I tried calling him back several times, but his number kept going straight to voicemail.")
      , ("Do you know where his papers or notes might be?", "Well, he has a big safe in the basement. I guess that's where he stored all his important documents.")
      , ("Who else could have known about this safe?", "I don’t know... I'm pretty sure he never shared this with anybody. He would have to have incredible trust in you to tell you that. I'm not even fully sure what might be hiding there.")
      ]
    )
  ]

askPerson :: Room -> Person -> IO ()
askPerson currentRoom person = do
  let peopleHere = Map.findWithDefault [] currentRoom peopleInRoom
  if person `elem` peopleHere
    then case Map.lookup person dialogues of
      Just qaList -> do
        putStrLn $ "\nTalking to " ++ show person ++ "..."
        askQuestions qaList
      Nothing -> putStrLn "This person doesn't want to talk."
    else putStrLn "There is no such person here."

askQuestions :: [(Question, Answer)] -> IO ()
askQuestions [] = putStrLn "No more questions."
askQuestions qaList = do
  putStrLn "\nAvailable questions:"
  mapM_ (\(i, (q, _)) -> putStrLn $ show i ++ ". " ++ q) (zip [1..] qaList)
  putStrLn "Enter the number of the question you want to ask (or 0 to stop):"
  putStr "> "
  hFlush stdout
  choiceStr <- getLine
  case reads choiceStr of
    [(0, "")] -> putStrLn "You ended the conversation."
    [(n, "")] | n >= 1 && n <= length qaList -> do
      let (_, answer) = qaList !! (n - 1)
      putStrLn ("\nAnswer: " ++ answer)
      let qaList' = take (n-1) qaList ++ drop n qaList
      askQuestions qaList'
    _ -> do
      putStrLn "Invalid choice."
      askQuestions qaList




type GameState = Room

main :: IO ()
main = do
  putStrLn "Welcome to the Blackwood Hotel!"
  gameLoop Lobby

gameLoop :: GameState -> IO ()
gameLoop currentRoom = do
  putStrLn $ "\nYou are in: " ++ show currentRoom
  putStrLn $ roomDescription currentRoom
  let people = Map.findWithDefault [] currentRoom peopleInRoom
  mapM_ (putStrLn . describePerson) people
  putStrLn $ "From here you can go to: " ++ show (Map.findWithDefault [] currentRoom neighbors)
  putStr "> "
  hFlush stdout
  command <- getLine
  (continue, nextRoom) <- handleCommand command currentRoom
  if continue
    then gameLoop nextRoom
    else putStrLn "Goodbye!"

handleCommand :: String -> GameState -> IO (Bool, GameState)
handleCommand input currentRoom =
  case words input of
    ["move", roomStr] ->
      case reads roomStr of
        [(room, "")] ->
          if room `elem` Map.findWithDefault [] currentRoom neighbors
            then do
              return (True, room)
            else do
              putStrLn "You can't go there from here."
              return (True, currentRoom)
        _ -> do
          putStrLn "Unknown room."
          return (True, currentRoom)
    ["ask", personStr] ->
      case reads personStr of
        [(person, "")] -> do
          askPerson currentRoom person
          return (True, currentRoom)
        _ -> do
          putStrLn "Unknown person."
          return (True, currentRoom)
    ["quit"] -> do
      return (False, currentRoom)
    _ -> do
      putStrLn "Unknown command. Use: move <RoomName> or ask <PersonName> or quit."
      return (True, currentRoom)
