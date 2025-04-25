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

type GameState = Room

main :: IO ()
main = do
  putStrLn "Welcome to the Blackwood Hotel!"
  gameLoop Lobby

gameLoop :: GameState -> IO ()
gameLoop currentRoom = forever $ do
  putStrLn $ "\nYou are in: " ++ show currentRoom
  putStrLn $ roomDescription currentRoom
  let people = Map.findWithDefault [] currentRoom peopleInRoom
  mapM_ (putStrLn . describePerson) people
  putStrLn $ "From here you can go to: " ++ show (Map.findWithDefault [] currentRoom neighbors)
  putStr "> "
  hFlush stdout
  command <- getLine
  handleCommand command currentRoom

handleCommand :: String -> GameState -> IO ()
handleCommand input currentRoom =
  case words input of
    ["move", roomStr] ->
      case reads roomStr of
        [(room, "")] ->
          if room `elem` Map.findWithDefault [] currentRoom neighbors
            then gameLoop room
            else do
              putStrLn "You can't go there from here."
              gameLoop currentRoom
        _ -> do
          putStrLn "Unknown room."
          gameLoop currentRoom
    _ -> do
      putStrLn "Unknown command. Use: move <RoomName>"
      gameLoop currentRoom
