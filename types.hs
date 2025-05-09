module Types where

import Data.Map (Map)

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

type Question = String

type Answer = String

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
