/* Investigation at the Blackwood Hotel by Maks Domagala, Alesia Filinkova, Diana Pelin*/
:- dynamic location/1, solved_puzzle/2, has/1, asked/2, know/1, locked/2, opened/1.

/* This rule prints out begin of history and tells where you are. */
start :- 
    write('Welcome to the Blackwood Hotel!'), nl,
    write('The owner - Jonathan Blackwood, has disappeared and you are tasked with solving the mystery.'), nl,
    write('You have been called in by his subordinate - Eleanor Price.'), nl,
    write('You need to find out what happened.'), nl,
    write('Move around, solve puzzles and find clues.'), nl,
    write('Use "help." to view commands.'), nl, nl,
    write('You are in the hotel lobby.'), nl,
    write('From here you can go to the hallway.'), nl,
    write('Eleanor stands before you.'), nl,
    write("First, explore the hotel owner's office,"), nl,
    write('the last place he was seen at.'), nl.


/* This rule just writes out game instructions. */
help :- 
    nl,
    write('Available commands:'), nl,
    write('- move(Room).         (Moving to a room)'), nl,
    write('- search.             (Look for clues and hints)'), nl,
    write('- ask(Person).        (To interrogate a person. Keep asking questions until they run out.)'), nl,
    write('- solve("answer").     (Enter the answer to the riddle)'), nl,
    write('- use(Key, Target).   (Use key from inventory to open target)'), nl,
    write('- accuse(Person).     (Try to solve the case)'), nl,
    write('- inventory.          (View items found)'), nl,
    write('- information.        (View case details)'), nl,
    write('- current_location.   (Show where the player is now)'), nl,
    write('- help.               (Show list of commands)'), nl,
    nl.


location(lobby).


/* rooms and their descriptions */
room(lobby).
room(hallway).
room(room_101).
room(room_102).
room(room_103).
room(room_104).
room(administrator_room).
room(basement).
room(office).

door(lobby, hallway).
door(hallway, room_101).
door(hallway, room_102).
door(hallway, room_103).
door(hallway, room_104).
door(hallway, administrator_room).
door(hallway, office).
door(office, basement).

room_description(lobby) :-
    write("You are in the lobby of an old hotel. 
Dusty carpets and the smell of dampness create an oppressive atmosphere.").
room_description(hallway) :- 
    write("A long, dimly lit hallway. 
As you step forward, the occasional creaking of old floorboards breaks the silence.").
room_description(room_103) :-
    write("There is an antique desk in the room. 
It's fully covered in a thick layer of dust.").
room_description(room_102) :-
    write("The room is covered in dust, as if no one had been there for years.").
room_description(administrator_room) :-
    write("The old portrait on the wall gives you a strange feeling that you are being watched.").
room_description(room_101) :-
    write("The window overlooks an overgrown garden. 
There is an antique wardrobe in the room, locked with a key.").
room_description(room_104) :-
    write("A dim light filters through the heavy curtains.
The room is rife with a strong smell of smoked tobacco.
Someone had to have been here recently.").
room_description(office) :- 
    write("The whole room is in chaos - almost if a tornado came through.
You step through pages upon pages of documents, all evenly scattered on the floor.
Most drawers, cupboards, and boxes were emptied, with their contents carelessly thrown out.
Blackwood's chair was tipped over and thrown in the corner.
Something bad happened here. 
Either someone tried to find something valuable, or there was a violent fight.").
room_description(basement) :-
    write("The basement is pitch black. 
You can smell a strong stench of mold.
There's something unnerving about it, 
You feel uneasy and anxious.
Almost as if there's someone watching you from the dark corners of the room.").


/* people and their descriptions */
person(wilson, hallway).
person(livingston, room_101).
person(eleanor, lobby).

person_description(wilson) :-
    write("You see the Wilson - the hotel administrator. Maybe he knows something?"), nl.
person_description(livingston) :-
    write("This is Richard Livingston, an influential financier. He is clearly not excited about your visit."), nl.
person_description(eleanor) :-
    write("You meet Eleanor Price, the one who called you to investigate Blackwood's disappearance. She looks worried."), nl.


/* riddles and their descriptions */
puzzle(office, bookshelf_puzzle, "left"). 
puzzle(administrator_room, levers_puzzle, "up, down, up").
puzzle(room_101, paintings_puzzle, "red, blue, green").
puzzle(basement, safe_puzzle, "1937").

describe_puzzle(bookshelf_puzzle) :- 
    write('In front of you is an old bookshelf. It seems out of place. There might something hidden here.'), nl,
    write('Indicate in which direction the books should be moved.'), nl.
describe_puzzle(levers_puzzle) :- 
    write('There are three levers on the wall. They can move up and down. Set them in the correct position.'), nl.
describe_puzzle(paintings_puzzle) :- 
    write('There are three paintings hanging on the wall: green, red and blue.'), nl, 
    write('I think I have seen a combination of these three colors somewhere before. Arrange the pictures in the correct order.'), nl.
describe_puzzle(safe_puzzle) :- 
    write('You found an old safe. Enter the code to open it.'), nl.


/* hints and their descriptions */
hint(bookshelf_hint, lobby).
hint(levers_hint, room_103).
hint(paintings_hint, hallway).
hint(documents, room_101).
hint(date, office).
hint(note1, office).
hint(note2, office).

describe_hint(bookshelf_hint, 'There\'s an inscription on the wall: "The left path is the path to truth."').
describe_hint(levers_hint, 'Note: "The rhythm of the waves: up, down, up."').
describe_hint(paintings_hint, 'Note: The colors written on it are red, blue, green.').
describe_hint(documents,'Documents about the completed transaction. The date of signing the transaction coincides with the date of the murder. So Livingstone was telling the truth. Then why did Wilson lie?').
describe_hint(date, "There is a huge painting hanging in the office opposite the door. It depicts Blackwood's Hotel and has the date 1937 underneath. Apparently this is the year the hotel opened.").
describe_hint(note1, 'Hint: The money is in the basement, but...').
describe_hint(note2, "Torn note: If I'm not back by midnight, check the basement. You should find...").


/* clues and their descriptions */
clue(money, administrator_room).
clue(bloody_clothes, room_101).
clue(gun, basement).
clue(business_card, office).

describe_clue(money, "The huge cabinet is completely filled with money. 
On the very top shelf are all the hotel ownership documents and Blackwood's will, 
which states that in the event of his death the hotel will go to Eleanor.").
describe_clue(bloody_clothes, "Bloody handkerchief found under Livingston's bed").
describe_clue(gun, "In the safe lies Blackwood's dead body with a bullet in the back next to a loaded gun.
No doubt he was killed here, The safe and the basement were locked. 
There are no fingerprints on the gun. The whole safe is completely empty, strange.").
describe_clue(business_card, "Livingston's business card was in the desk drawer.").


/* keys and locked objects */ 
locked(basement, old_key). 
locked(desk_drawer, small_key). 
locked(administrator_room, room_key).

object_room(basement, basement).
object_room(desk_drawer, office).
object_room(administrator_room, administrator_room).

key(small_key, office).
key(old_key, room_102).
key(room_key, hallway).

describe_key(small_key, 'There\'s a small key hidden behind the books. Maybe it would open the desk_drawer?').
describe_key(old_key, 'There\'s an old_key in the corner that might open something important. What if it opens the basement?').
describe_key(room_key, "There\'s a room_key on the floor. Maybe it's for the administrator's room?").


/* dialoges and their descriptions*/
dialogue(wilson, [
    ("Where were you the day Blackwood went missing?", "I was here at the hotel all evening."),
    ("Did you see anyone that evening?", "Yes, Livingston passed by at about nine o'clock in the evening. He must have been returning to his room. He lives in room 101."),
    ("Are you sure it was Livingston?", "Yes, there was another man staying that day,
He stayed in room 104, which is opposite to my room just by the entrance to the corridor.
He was much taller and fatter than Livingston. There's no way I'd confuse them."),
    ("So where is this man now?", "He checked out and left the next day as soon as the rain stopped. 
He said he was heading to a neighboring town. It started pouring again right after he left though. I assume he didn't make it and had to stay another night elsewhere."),
    ("What was your relationship with Blackwood?", "I... just worked for him. There's nothing more I can say.")
]).

dialogue(livingston, [
    ("Where were you the day Blackwood went missing?", "I was not at the hotel. I had meetings to attend in another city."),
    ("Did you know Blackwood?", "Of course, he was my business partner at one time, but it wasn't anything serious. Just a couple deals here and there."),
    ("The administrator says he saw you around nine in the evening.", "What? He's surely mistaken. I assume he confused me with someone else."),
    ("What is your relationship with Wilson?", "Nothing more than cordial. We crossed paths a couple of times when I stayed here and exchanged a couple of words. Don't really know the man to be honest.")
]).

dialogue(eleanor, [
    ("Did you know Blackwood well?", "Of course! We met when we were just kids. Years ago, when he inherited this hotel from his grandparents, he asked me to help him run it. That's why I'm here."),
    ("Where were you the day Blackwood went missing?", "Two days before it happened, my mother got very sick. She lives alone in another city so I had to be there quick.
    Nonetheless, he called me right before his mysterious disappearance. He wanted to tell me something very important. He seemed distressed. Unfortunately, our call got cut off for an unknown reason.
    I tried calling him back several times, but his number kept going straight to voicemail."),
    ("Do you know where his papers or notes might be?", "Well, he has a big safe in the basement. I guess that's where stored all his important documents."),
    ("Who else could have known about this safe?", "I don’t know... I'm pretty sure he never shared this with anybody. He would have to have incredible trust in you to tell you that. I'm not even fully sure what might be hiding there.")
]).

dialogue_note(wilson, "Where were you the day Blackwood went missing?", "Wilson was at the hotel all evening yesterday.").
dialogue_note(wilson, "Did you see anyone that evening?", "Wilson saw Livingston around 9 p.m. heading to room 101.").
dialogue_note(wilson, "Are you sure it was Livingston?", "Wilson insists that he could not have confused Livingston with another guest from Room 104.").
dialogue_note(wilson, "And where is this man now?", "The unknown person from room 104 left in the morning after the rain, heading to a neighboring town.").
dialogue_note(wilson, "What was your relationship with Blackwood?", "Wilson claims he was simply working for Blackwood, but his reaction seems suspicious.").

dialogue_note(livingston, "Where were you the day Blackwood went missing?", "Livingston claims he was not at the hotel because he was at a meeting in another city.").
dialogue_note(livingston, "Did you know Blackwood?", "Livingstone says he had encountered Blackwood at various business meetings, but they never had a serious venture together.").
dialogue_note(livingston, "The administrator says he saw you around nine in the evening.", "Livingston denies being at the hotel that evening. He claims Wilson was mistaken.").
dialogue_note(livingston, "What is your relationship with Wilson?", "Livingston claims he had little contact with Wilson other than occasional meetings at the hotel.").

dialogue_note(eleanor, "Did you know Blackwood well?", "Eleanor says she and Blackwood were childhood friends. She helps him run the hotel.").
dialogue_note(eleanor, "Where were you the day Blackwood went missing?", "Eleanor says that two days before Blackwood's disappearance, she left to care for her sick mother in another city and returned a week later.").
dialogue_note(eleanor, "Do you know where his papers or notes might be?", "Eleanor reveals that Blackwood had a safe in the basement where he kept important documents.").
dialogue_note(eleanor, "Who else could have known about this safe?", "Eleanor isn't sure, but if Blackwood told someone about the safe, it means he trusted that person very much.").


/* This rule describes how to move to room and check if player can move to room */
move(Room) :-
    location(CurrentRoom),
    (door(CurrentRoom, Room) ; door(Room, CurrentRoom)),
    (   locked(Room, _), \+ opened(Room)
    ->  format("~w is locked. You need a key.\n", [Room]), !,
        fail
    ;   true
    ),
    format("You have entered the ~w.\n", [Room]),
    room_description(Room),
    findall(NextRoom, (door(Room, NextRoom); door(NextRoom, Room)), Exits),
    format("From here you can get to ~w\n", [Exits]),
    retract(location(CurrentRoom)),
    assert(location(Room)),
    (   person(Person, Room), 
        dialogue(Person, Questions), 
        findall(Q, asked(Person, Q), AskedQuestions),
        subtract(Questions, AskedQuestions, RemainingQuestions),
        RemainingQuestions \= [] -> 
            person_description(Person)
    ;   true
    ).


/* This rule tells how to look for locked items/hints/riddles/clues/keys */
search :-
    location(Room),
    (   (   locked(Object, _), object_room(Object, Room), \+ opened(Object) -> 
            format("You noticed a locked ~w.\n", [Object]),
            FoundSomething = true
        ;   true
        ),

        findall(Description, 
        (hint(Hint, Room),
         describe_hint(Hint, Description),
         \+ know(Description)),
        NewHints),
        
        (   NewHints \= [] ->
            forall(member(Description, NewHints),
            (assert(know(Description)),
             format("~w\n", [Description]))),
            FoundSomething = true
        ;   true
        ),
        
        (   puzzle(Room, Puzzle, _), \+ solved_puzzle(Room, Puzzle) ->
            write('\nYou have discovered a riddle!\n'),
            describe_puzzle(Puzzle),
            write('Enter solve("answer") to solve.\n\n'),
            FoundSomething = true
        ;   true
        ),
        
        (   (\+ puzzle(Room, _, _); solved_puzzle(Room, _)),
            key(Key, Room), \+ has(Key) ->
            describe_key(Key, Description),
            assert(has(Key)),
            write(Description), nl,
            FoundSomething = true
        ;   true
        ),
        
        (   (\+ puzzle(Room, _, _); solved_puzzle(Room, _)),
            clue(Clue, Room),
            \+ has(Clue) ->
            describe_clue(Clue, Description),
            assert(has(Clue)),
            assert(know(Description)),
            format("You found: ~w\n", [Description]), 
            FoundSomething = true
        ;   true
        ),
        
        (   var(FoundSomething) ->
            write("There's nothing else interesting here.\n")
        ;   true
        )
    ).


/* This rule tells how to solve the riddle */
solve(Attempt) :- 
    location(Room), 
    puzzle(Room, Puzzle, Answer), 
    \+ solved_puzzle(Room, Puzzle), 
    (Attempt = Answer ->
        assert(solved_puzzle(Room, Puzzle)),
        write('You solved the riddle! Now you can look for clues.'), nl;
        write('Wrong answer. Try again.'), nl
    ).


/* These rules describe how to tell with person*/
ask(Person) :- 
    location(Room), person(Person, Room), !,
    (
        dialogue(Person, Questions), 
        findall(Q, asked(Person, Q), AskedQuestions),
        subtract(Questions, AskedQuestions, RemainingQuestions),
        (
            RemainingQuestions = [(Question, Answer) | Rest] -> 
                write(Question), nl,
                write(Person), write(": "), write(Answer), nl,
                assert(asked(Person, (Question, Answer))),
                dialogue_note(Person, Question, _),
                add_dialogue_note(Person, Question),
                (Rest = [] -> write("You have no more questions.\n"), nl ; true)
            ; 
            write("There's nothing else "), write(Person), write(" can tell us.\n"), nl
        )
    ).
ask(_) :- 
    write("There's no one here to talk to."), nl.


/* These rules describe how to use key*/
use(Key, Target) :-
    has(Key),                      
    locked(Target, Key),           
    !,                              
    retract(locked(Target, Key)),  
    assert(opened(Target)),         
    format("You used ~w and opened ~w.\n", [Key, Target]).

use(Key, _) :-
    has(Key),
    !,
    write("This item cannot be used here.\n").

use(_, _) :-
    write("You don't have such an item.\n").


/* This rule describes how to output current location and possible directions */
current_location :-  
    location(Room),
    format("You are in the ~w.\n", [Room]),
    findall(NextRoom, (door(Room, NextRoom); door(NextRoom, Room)), Exits),
    (Exits = [] -> write("There's no way out of here.\n")
    ; format("From here you can get to ~w\n", [Exits])).


/* This rule tells how to view inventory */
inventory :-
    findall(Item, has(Item), Items),
    (Items = [] 
    -> write('You have no items.\n')
    ;  write('Your items:\n'),
       print_list(Items)
    ).


/* This rule tells tow to view information that player know */
information :- 
    write('You know that:'), nl,
    write('- Eleanor is Blackwood\'s subordinate'), nl,
    findall(Info, know(Info), Infos),
    print_list(Infos).


/* This rule tells how to print list of items/information */
print_list([]).
print_list([H|T]) :-
    write('- '), write(H), nl, 
    print_list(T).


/* This rule tells how to add evidence to inventory */
add_clue(Clue) :-
    (   describe_hint(Clue, Description) 
    ->  assert(know(Description))
    ;   describe_clue(Clue, Description) 
    ->  assert(know(Description))
    ), !.


/* This rule tells how to add notes after a dialogue to information*/
add_dialogue_note(Person, Question) :-
    dialogue(Person, Questions),
    member((Question, _), Questions),
    dialogue_note(Person, Question, Note),
    assert(know(Note)).


/* This rule tells how to accuse the criminal */
accuse(Suspect) :-
    (Suspect == wilson,
    has(gun),
    has(money) ->
        write("You solved the case! Wilson is under arrest.\n He killed Blackwood for his money and tried to frame Livingston."),
        finish
    ;
        write("You don't have enough evidence or you chose the wrong suspect.\n")).


finish :-
        nl,
        write('The game is over. Please enter the "halt." command.'),
        nl.
