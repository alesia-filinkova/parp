Object subclass: Room [
    | name |
    
    Room class >> lobby [ ^self new name: 'Lobby' ]
    Room class >> hallway [ ^self new name: 'Hallway' ]
    Room class >> room101 [ ^self new name: 'Room101' ]
    Room class >> room102 [ ^self new name: 'Room102' ]
    Room class >> room103 [ ^self new name: 'Room103' ]
    Room class >> room104 [ ^self new name: 'Room104' ]
    Room class >> administratorRoom [ ^self new name: 'AdministratorRoom' ]
    Room class >> basement [ ^self new name: 'Basement' ]
    Room class >> office [ ^self new name: 'Office' ]
    
    name: aName [ name := aName ]
    name [ ^name ]
    
    = other [ ^self class = other class and: [name = other name] ]
    hash [ ^name hash ]
    
    printOn: aStream [ aStream nextPutAll: name ]
]

Object subclass: Person [
    | name |
    
    Person class >> wilson [ ^self new name: 'Wilson' ]
    Person class >> livingston [ ^self new name: 'Livingston' ]
    Person class >> eleanor [ ^self new name: 'Eleanor' ]
    
    name: aName [ name := aName ]
    name [ ^name ]
    
    = other [ ^self class = other class and: [name = other name] ]
    hash [ ^name hash ]
    
    printOn: aStream [ aStream nextPutAll: name ]
]

Object subclass: GameState [
    | currentRoom foundHints foundKeys foundClues solvedPuzzles 
      openedObjects askedQuestions questionNotes keyLocations |
    
    GameState class >> new [
        | state |
        state := super new.
        state initialize.
        ^state
    ]
    
    initialize [
        currentRoom := Room lobby.
        foundHints := OrderedCollection new.
        foundKeys := OrderedCollection new.
        foundClues := OrderedCollection new.
        solvedPuzzles := OrderedCollection new.
        openedObjects := OrderedCollection new.
        askedQuestions := OrderedCollection new.
        questionNotes := OrderedCollection new.
        keyLocations := Dictionary new.
    ]
    
    currentRoom [ ^currentRoom ]
    currentRoom: aRoom [ currentRoom := aRoom ]
    foundHints [ ^foundHints ]
    foundKeys [ ^foundKeys ]
    foundClues [ ^foundClues ]
    solvedPuzzles [ ^solvedPuzzles ]
    openedObjects [ ^openedObjects ]
    askedQuestions [ ^askedQuestions ]
    questionNotes [ ^questionNotes ]
    keyLocations [ ^keyLocations ]
    keyLocations: aDict [ keyLocations := aDict ]
]

Object subclass: GameData [
    
    GameData class >> roomDescription: room [
        room name = 'Lobby' ifTrue: [
            ^'You are in the lobby of an old hotel. Dusty carpets and the smell of dampness create an oppressive atmosphere.'
        ].
        room name = 'Hallway' ifTrue: [
            ^'A long, dimly lit hallway. As you step forward, the occasional creaking of old floorboards breaks the silence.'
        ].
        room name = 'Room103' ifTrue: [
            ^'There is an antique desk in the room. It''s fully covered in a thick layer of dust.'
        ].
        room name = 'Room102' ifTrue: [
            ^'The room is covered in dust, as if no one had been there for years.'
        ].
        room name = 'AdministratorRoom' ifTrue: [
            ^'The old portrait on the wall gives you a strange feeling that you are being watched.'
        ].
        room name = 'Room101' ifTrue: [
            ^'The window overlooks an overgrown garden. There is an antique wardrobe in the room, locked with a key.'
        ].
        room name = 'Room104' ifTrue: [
            ^'A dim light filters through the heavy curtains. The room is rife with a strong smell of smoked tobacco. Someone had to have been here recently.'
        ].
        room name = 'Office' ifTrue: [
            ^'The whole room is in chaos - almost if a tornado came through. You step through pages upon pages of documents, all evenly scattered on the floor. Most drawers, cupboards, and boxes were emptied, with their contents carelessly thrown out. Blackwood''s chair was tipped over and thrown in the corner. Something bad happened here. Either someone tried to find something valuable, or there was a violent fight.'
        ].
        room name = 'Basement' ifTrue: [
            ^'The basement is pitch black. You can smell a strong stench of mold. There''s something unnerving about it, You feel uneasy and anxious. Almost as if there''s someone watching you from the dark corners of the room.'
        ].
        ^'Unknown room'
    ]
    
    GameData class >> hintsFor: room [
        | hints |
        hints := Dictionary new.
        hints at: 'Lobby' put: #('There''s an inscription on the wall: "The left path is the path to truth."').
        hints at: 'Room103' put: #('Note: "The rhythm of the waves: up_down_up."').
        hints at: 'Hallway' put: #('Note: The colors written on it are red_blue_green.').
        hints at: 'Room101' put: #('Documents about the completed transaction.').
        hints at: 'Office' put: #('There is a painting with the date 1937.' 'A note about money in the basement.' 'A torn note about checking the basement.').
        ^hints at: room name ifAbsent: [#()]
    ]
    
    GameData class >> cluesFor: room [
        | clues |
        clues := Dictionary new.
        clues at: 'AdministratorRoom' put: #('A cabinet full of money and hotel documents.').
        clues at: 'Room101' put: #('A bloody handkerchief found under the bed.').
        clues at: 'Basement' put: #('Blackwood''s body with a bullet next to a gun.').
        clues at: 'Office' put: #('Livingston''s business card in a drawer.').
        ^clues at: room name ifAbsent: [#()]
    ]
    
    GameData class >> puzzleFor: room [
        | puzzles |
        puzzles := Dictionary new.
        puzzles at: 'Office' put: #('Bookshelf puzzle to move books.' 'left').
        puzzles at: 'AdministratorRoom' put: #('Three levers puzzle.' 'up_down_up').
        puzzles at: 'Room101' put: #('Paintings arrangement puzzle.' 'red_blue_green').
        puzzles at: 'Basement' put: #('Enter the code to open safe' '1937').
        ^puzzles at: room name ifAbsent: [nil]
    ]
    
    GameData class >> neighborsFor: room [
        | neighbors |
        neighbors := Dictionary new.
        neighbors at: 'Lobby' put: #('Hallway').
        neighbors at: 'Room101' put: #('Hallway').
        neighbors at: 'Room102' put: #('Hallway').
        neighbors at: 'Room103' put: #('Hallway').
        neighbors at: 'Room104' put: #('Hallway').
        neighbors at: 'AdministratorRoom' put: #('Hallway').
        neighbors at: 'Hallway' put: #('Lobby' 'Room101' 'Room102' 'Room103' 'Room104' 'AdministratorRoom' 'Office').
        neighbors at: 'Office' put: #('Hallway' 'Basement').
        neighbors at: 'Basement' put: #('Office').
        ^neighbors at: room name ifAbsent: [#()]
    ]
    
    GameData class >> peopleInRoom: room [
        | people |
        people := Dictionary new.
        people at: 'Lobby' put: #('Eleanor').
        people at: 'Hallway' put: #('Wilson').
        people at: 'Room101' put: #('Livingston').
        ^people at: room name ifAbsent: [#()]
    ]
    
    GameData class >> describePerson: person [
        person name = 'Wilson' ifTrue: [
            ^'You see Wilson – the hotel administrator. Maybe he knows something?'
        ].
        person name = 'Livingston' ifTrue: [
            ^'This is Richard Livingston, an influential financier. He is clearly not excited about your visit.'
        ].
        person name = 'Eleanor' ifTrue: [
            ^'You meet Eleanor Price, the one who called you to investigate Blackwood''s disappearance. She looks worried.'
        ].
        ^'Unknown person'
    ]
    
    GameData class >> questionsFor: person [
        person name = 'Wilson' ifTrue: [
            ^#(
                ('Where were you the day Blackwood went missing?' 'I was here at the hotel all evening.')
                ('Did you see anyone that evening?' 'Yes, Livingston passed by at about nine o''clock in the evening. He must have been returning to his room. He lives in room 101.')
                ('Are you sure it was Livingston?' 'Yes, there was another man staying that day. He stayed in room 104, which is opposite to my room just by the entrance to the corridor. He was much taller and fatter than Livingston. There''s no way I''d confuse them.')
                ('So where is this man now?' 'He checked out and left the next day as soon as the rain stopped. He said he was heading to a neighboring town. It started pouring again right after he left though. I assume he didn''t make it and had to stay another night elsewhere.')
                ('What was your relationship with Blackwood?' 'I... just worked for him. There''s nothing more I can say.')
            )
        ].
        person name = 'Livingston' ifTrue: [
            ^#(
                ('Where were you the day Blackwood went missing?' 'I was not at the hotel. I had meetings to attend in another city.')
                ('Did you know Blackwood?' 'Of course, he was my business partner at one time, but it wasn''t anything serious. Just a couple deals here and there.')
                ('The administrator says he saw you around nine in the evening.' 'What? He''s surely mistaken. I assume he confused me with someone else.')
                ('What is your relationship with Wilson?' 'Nothing more than cordial. We crossed paths a couple of times when I stayed here and exchanged a couple of words. Don''t really know the man to be honest.')
            )
        ].
        person name = 'Eleanor' ifTrue: [
            ^#(
                ('Did you know Blackwood well?' 'Of course! We met when we were just kids. Years ago, when he inherited this hotel from his grandparents, he asked me to help him run it. That''s why I''m here.')
                ('Where were you the day Blackwood went missing?' 'Two days before it happened, my mother got very sick. She lives alone in another city so I had to be there quick. Nonetheless, he called me right before his mysterious disappearance. He wanted to tell me something very important. He seemed distressed. Unfortunately, our call got cut off for an unknown reason. I tried calling him back several times, but his number kept going straight to voicemail.')
                ('Do you know where his papers or notes might be?' 'Well, he has a big safe in the basement. I guess that''s where he stored all his important documents.')
                ('Who else could have known about this safe?' 'I don''t know... I''m pretty sure he never shared this with anybody. He would have to have incredible trust in you to tell you that. I''m not even fully sure what might be hiding there.')
            )
        ].
        ^#()
    ]
    
    GameData class >> lockedObjects [
        | objects |
        objects := Dictionary new.
        objects at: 'Basement' put: 'old_key'.
        objects at: 'desk_drawer' put: 'small_key'.
        objects at: 'AdministratorRoom' put: 'room_key'.
        ^objects
    ]
    
    GameData class >> objectLocations [
        | locations |
        locations := Dictionary new.
        locations at: 'Basement' put: 'Office'.
        locations at: 'desk_drawer' put: 'Office'.
        locations at: 'AdministratorRoom' put: 'Hallway'.
        ^locations
    ]
]

Object subclass: DetectiveGame [
    | gameState |
    
    DetectiveGame class >> new [
        | game |
        game := super new.
        game initialize.
        ^game
    ]
    
    initialize [
        gameState := GameState new.
        self generateKeyLocations.
    ]
    
    generateKeyLocations [
        | possibleRooms r1 r2 keyLocs |
        possibleRooms := #('Hallway' 'Room102' 'Room103' 'Room104').
        r1 := possibleRooms at: (Random between: 1 and: possibleRooms size).
        r2 := possibleRooms at: (Random between: 1 and: possibleRooms size).
        [r1 = r2] whileTrue: [
            r2 := possibleRooms at: (Random between: 1 and: possibleRooms size)
        ].
        
        keyLocs := Dictionary new.
        keyLocs at: 'Office' put: #('small_key').
        keyLocs at: r1 put: #('old_key').
        keyLocs at: r2 put: #('room_key').
        gameState keyLocations: keyLocs.
    ]
    
    start [
        'Welcome to the Blackwood Hotel!' printNl.
        'Type ''help'' for list of available commands.' printNl.
        self gameLoop.
    ]
    
    gameLoop [
        [true] whileTrue: [
            | input |
            '> ' display.
            input := stdin nextLine.
            input ifNil: [^self].
            (self handleCommand: input) ifTrue: [^self].
        ]
    ]
    
    handleCommand: input [
        | words |
        words := input subStrings.
        words isEmpty ifTrue: [^false].
        
        (words first = 'quit') ifTrue: [
            'Goodbye!' printNl.
            ^true
        ].
        
        (words first = 'help') ifTrue: [
            self showHelp.
            ^false
        ].
        
        (words first = 'move' and: [words size >= 2]) ifTrue: [
            self moveToRoom: (words at: 2).
            ^false
        ].
        
        (words first = 'search') ifTrue: [
            self search.
            ^false
        ].
        
        (words first = 'solve' and: [words size >= 2]) ifTrue: [
            self solve: (words at: 2).
            ^false
        ].
        
        (words first = 'ask' and: [words size >= 2]) ifTrue: [
            self askPerson: (words at: 2).
            ^false
        ].
        
        (words first = 'use' and: [words size >= 3]) ifTrue: [
            self use: (words at: 2) target: (words at: 3).
            ^false
        ].
        
        (words first = 'inventory') ifTrue: [
            self showInventory.
            ^false
        ].
        
        (words first = 'information') ifTrue: [
            self showInformation.
            ^false
        ].
        
        (words first = 'accuse' and: [words size >= 2]) ifTrue: [
            self accuse: (words at: 2).
            ^false
        ].
        
        (words first = 'current' and: [words size >= 2] and: [(words at: 2) = 'location']) ifTrue: [
            self currentLocation.
            ^false
        ].
        
        'Unknown command. Type ''help'' for available commands.' printNl.
        ^false
    ]
    
    moveToRoom: roomName [
        | targetRoom neighbors currentName lockedObjects |
        targetRoom := self roomFromName: roomName.
        targetRoom ifNil: [
            'Unknown room.' printNl.
            ^self
        ].
        
        currentName := gameState currentRoom name.
        neighbors := GameData neighborsFor: gameState currentRoom.
        
        (neighbors includes: roomName) ifFalse: [
            'You can''t go there from here.' printNl.
            ^self
        ].
        
        lockedObjects := GameData lockedObjects.
        ((lockedObjects includesKey: roomName) and: [
            (gameState openedObjects includes: roomName) not
        ]) ifTrue: [
            ('The door to ', roomName, ' is locked.') printNl.
            ^self
        ].
        
        gameState currentRoom: targetRoom.
        self describeCurrentRoom.
    ]
    
    roomFromName: name [
        name = 'Lobby' ifTrue: [^Room lobby].
        name = 'Hallway' ifTrue: [^Room hallway].
        name = 'Room101' ifTrue: [^Room room101].
        name = 'Room102' ifTrue: [^Room room102].
        name = 'Room103' ifTrue: [^Room room103].
        name = 'Room104' ifTrue: [^Room room104].
        name = 'AdministratorRoom' ifTrue: [^Room administratorRoom].
        name = 'Basement' ifTrue: [^Room basement].
        name = 'Office' ifTrue: [^Room office].
        ^nil
    ]
    
    personFromName: name [
        name = 'Wilson' ifTrue: [^Person wilson].
        name = 'Livingston' ifTrue: [^Person livingston].
        name = 'Eleanor' ifTrue: [^Person eleanor].
        ^nil
    ]
    
    describeCurrentRoom [
        | room roomName people |
        room := gameState currentRoom.
        roomName := room name.
        
        ('', 'You are in: ', roomName) printNl.
        (GameData roomDescription: room) printNl.
        
        people := GameData peopleInRoom: room.
        people do: [:personName |
            | person |
            person := self personFromName: personName.
            person ifNotNil: [
                (GameData describePerson: person) printNl.
            ]
        ].
        
        ('From here you can go to: ', (GameData neighborsFor: room) printString) printNl.
    ]
    
    search [
        | room hintsInRoom keysInRoom cluesInRoom newHints newKeys newClues puzzle message allCluesInRoom |
        room := gameState currentRoom.
        
        hintsInRoom := GameData hintsFor: room.
        keysInRoom := gameState keyLocations at: room name ifAbsent: [#()].
        
        allCluesInRoom := GameData cluesFor: room.
        cluesInRoom := (gameState solvedPuzzles includes: room name) 
            ifTrue: [allCluesInRoom] 
            ifFalse: [#()].
        
        newHints := hintsInRoom reject: [:hint | gameState foundHints includes: hint].
        newKeys := keysInRoom reject: [:key | gameState foundKeys includes: key].
        newClues := cluesInRoom reject: [:clue | gameState foundClues includes: clue].
        
        puzzle := GameData puzzleFor: room.
        
        message := ''.
        (newHints isEmpty and: [newKeys isEmpty] and: [newClues isEmpty] and: [puzzle isNil or: [gameState solvedPuzzles includes: room name]]) ifTrue: [
            'There''s nothing else interesting here.' printNl.
            ^self
        ].
        
        newHints do: [:hint | ('Hint: ', hint) printNl].
        newKeys do: [:key | ('You found a key: ', key) printNl].
        newClues do: [:clue | ('You found a clue: ', clue) printNl].
        
        (puzzle notNil and: [(gameState solvedPuzzles includes: room name) not]) ifTrue: [
            ('You discovered a puzzle: ', puzzle first) printNl.
        ].
        
        gameState foundHints addAll: newHints.
        gameState foundKeys addAll: newKeys.
        gameState foundClues addAll: newClues.
    ]
    
    solve: attempt [
        | room puzzle |
        room := gameState currentRoom.
        puzzle := GameData puzzleFor: room.
        
        puzzle ifNil: [
            'There is no puzzle to solve here.' printNl.
            ^self
        ].
        
        (attempt = puzzle second and: [(gameState solvedPuzzles includes: room name) not]) ifTrue: [
            gameState solvedPuzzles add: room name.
            'You solved the riddle! Now you can look for clues.' printNl.
        ] ifFalse: [
            'Wrong answer. Try again.' printNl.
        ]
    ]
    
    askPerson: personName [
        | person people questions |
        person := self personFromName: personName.
        person ifNil: [
            'Unknown person.' printNl.
            ^self
        ].
        
        people := GameData peopleInRoom: gameState currentRoom.
        (people includes: personName) ifFalse: [
            'There is no such person here.' printNl.
            ^self
        ].
        
        questions := GameData questionsFor: person.
        questions isEmpty ifTrue: [
            'You don''t have questions to ask.' printNl.
            ^self
        ].
        
        self askQuestions: person questions: questions.
    ]
    
    askQuestions: person questions: qaList [
        | availableQuestions |
        availableQuestions := qaList reject: [:qa |
            gameState askedQuestions anySatisfy: [:asked |
                (asked first = person name) and: [asked second = qa first]
            ]
        ].
        
        availableQuestions isEmpty ifTrue: [
            'No more questions.' printNl.
            ^self
        ].
        
        [availableQuestions notEmpty] whileTrue: [
            | input choice |
            '' printNl.
            'Available questions:' printNl.
            1 to: availableQuestions size do: [:i |
                (i printString, '. ', (availableQuestions at: i) first) printNl.
            ].
            'Enter the number of the question you want to ask (or 0 to stop):' printNl.
            '> ' display.
            
            input := stdin nextLine.
            input ifNil: [^self].
            
            choice := input asInteger.
            choice = 0 ifTrue: [
                'You ended the conversation.' printNl.
                ^self
            ].
            
            (choice >= 1 and: [choice <= availableQuestions size]) ifTrue: [
                | qa question answer |
                qa := availableQuestions at: choice.
                question := qa first.
                answer := qa second.
                
                ('', 'Answer: ', answer) printNl.
                
                gameState askedQuestions add: {person name. question}.
                gameState questionNotes add: ('Asked ', person name, ' about: ', question).
                
                availableQuestions := availableQuestions copyWithout: qa.
            ] ifFalse: [
                'Invalid choice.' printNl.
            ]
        ]
    ]
    
    use: key target: targetName [
        | lockedObjects objectLocations targetLocation |
        (gameState foundKeys includes: key) ifFalse: [
            'You don''t have such an item.' printNl.
            ^self
        ].
        
        lockedObjects := GameData lockedObjects.
        (lockedObjects includesKey: targetName) ifFalse: [
            'This item cannot be used here.' printNl.
            ^self
        ].
        
        ((lockedObjects at: targetName) = key) ifFalse: [
            'This key doesn''t fit here.' printNl.
            ^self
        ].
        
        (gameState openedObjects includes: targetName) ifTrue: [
            'This is already open.' printNl.
            ^self
        ].
        
        objectLocations := GameData objectLocations.
        targetLocation := objectLocations at: targetName ifAbsent: [''].
        (targetLocation = gameState currentRoom name) ifFalse: [
            'The target is not in this room.' printNl.
            ^self
        ].
        
        gameState openedObjects add: targetName.
        ('You used ', key, ' and opened ', targetName, '.') printNl.
    ]
    
    showInventory [
        | keys clues items |
        keys := gameState foundKeys.
        clues := gameState foundClues.
        items := OrderedCollection new.
        items addAll: keys.
        items addAll: clues.
        
        items isEmpty ifTrue: [
            'You have no items.' printNl.
        ] ifFalse: [
            'Your items:' printNl.
            items do: [:item | ('- ', item) printNl].
        ]
    ]
    
    showInformation [
        'You know that:' printNl.
        '- Eleanor is Blackwood''s subordinate' printNl.
        gameState foundHints do: [:hint | ('- ', hint) printNl].
        gameState foundClues do: [:clue | ('- ', clue) printNl].
        gameState questionNotes do: [:note | ('- ', note) printNl].
    ]
    
    accuse: suspect [
        | suspectLower |
        suspectLower := suspect asLowercase.
        
        (suspectLower = 'wilson' and: [
            (gameState foundClues includes: 'Blackwood''s body with a bullet next to a gun.') and: [
                gameState foundClues includes: 'A cabinet full of money and hotel documents.'
            ]
        ]) ifTrue: [
            'You solved the case! Wilson is under arrest.' printNl.
            'He killed Blackwood for his money and tried to frame Livingston.' printNl.
            '' printNl.
            'The game is over. Please enter the "quit" command.' printNl.
        ] ifFalse: [
            'You don''t have enough evidence or you chose the wrong suspect.' printNl.
        ]
    ]
    
    currentLocation [
        | room exits people |
        room := gameState currentRoom.
        exits := GameData neighborsFor: room.
        people := GameData peopleInRoom: room.
        
        ('Current location: ', room name) printNl.
        (GameData roomDescription: room) printNl.
        
        people notEmpty ifTrue: [
            '' printNl.
            'People here:' printNl.
            people do: [:personName |
                | person |
                person := self personFromName: personName.
                person ifNotNil: [
                    (GameData describePerson: person) printNl.
                ]
            ].
        ].
        
        ('', 'Exits: ', exits printString) printNl.
    ]
    
    showHelp [
        'Available commands:' printNl.
        '  move <Room>         - Move to another room' printNl.
        '  search              - Search the current room for clues, hints and items' printNl.
        '  solve <answer>      - Attempt to solve a puzzle in current room' printNl.
        '  ask <Person>        - Talk to a person in current room' printNl.
        '  use <Key> <Target>  - Use a key to unlock something' printNl.
        '  inventory           - View items you have collected' printNl.
        '  information         - View what you know about the case' printNl.
        '  accuse <Person>     - Accuse someone of the crime' printNl.
        '  current location    - Show your current location and possible exits' printNl.
        '  help                - Show this help message' printNl.
        '  quit                - Quit the game' printNl.
        'Note: Room and Person names are case-sensitive!' printNl.
    ]
]

DetectiveGame new start.
