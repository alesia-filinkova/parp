module Descriptions
  ( hints,
    clues,
    puzzles,
    roomDescription,
    describePerson,
    dialogues,
    lockedObjects,
    objectLocations,
    dialogueNotes,
  )
where

import Data.Map (Map)
import Data.Map qualified as Map
import Types


hints :: Map Room [String]
hints =
  Map.fromList
    [ (Lobby, ["There's an inscription on the wall: \"The left path is the path to truth.\""]),
      (Room103, ["Note: \"The rhythm of the waves: up_down_up.\""]),
      (Hallway, ["Note: The colors written on it are red_blue_green."]),
      (Room101, ["Documents about the completed transaction."]),
      (Office, ["There is a painting with the date 1937.", "A note about money in the basement.", "A torn note about checking the basement."])
    ]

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


describePerson :: Person -> String
describePerson Wilson = "You see Wilson – the hotel administrator. Maybe he knows something?"
describePerson Livingston = "This is Richard Livingston, an influential financier. He is clearly not excited about your visit."
describePerson Eleanor = "You meet Eleanor Price, the one who called you to investigate Blackwood's disappearance. She looks worried."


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