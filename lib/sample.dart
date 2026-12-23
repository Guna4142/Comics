// Built-in example story (same text as sample/no_blanks_no_dinner.txt).
const sampleScript = r"""
TITLE: No Blanks. No Dinner.

SCENE: The Hunger Hook
PLACE: home
NOTE: Front door opens
PROP: door, bag
HUSBAND (tired): I am starving. Tell me dinner is ready.

PANEL
PROP: table, covered plate
WIFE (calm): It is. Finish this 5-question game first, and the plate is yours.

SCENE: The Trap Springs
HUSBAND (smirk): A quiz? That's it? Easy. Watch me finish in ten seconds.

PANEL
NOTE: He taps tile 1
SCREEN: Question 1: My exact birthday (DD/MM/YYYY)?

PANEL
HUSBAND (shock): Wait... no options? It's all fill-in-the-blanks?
PROP: glass
WIFE (calm): You said ten seconds. Eight left.

SCENE: Rapid Panic
SCREEN (wrong): Question 2: What was the FIRST gift you ever gave me?
NOTE: He types frantically
SHOW: HUSBAND (panic)

PANEL
SCREEN: Question 3: What color was my dress on our first date?
NOTE: He looks up for a hint. She just stares.
SHOW: HUSBAND (shock)
SHOW: WIFE (calm)

PANEL
SCREEN: Question 4: Name of my childhood best friend?
NOTE: Pure terror
SHOW: HUSBAND (panic)

SCENE: The Emergency Escape
NOTE: He secretly sets off his own ringtone
PROP: phone
HUSBAND (shout): OH! Hello?! Boss? Right now?!

PANEL
PROP: door
HUSBAND (panic): Babe, huge server crash at the office. Urgent call. You eat first, I'll handle this and come back!
NOTE: He sprints out without waiting

SCENE: The Savage Ending
SCREEN: Score: 0 / 5
NOTE: She hasn't moved an inch
PROP: table, covered plate
SHOW: WIFE (calm)

PANEL
PROP: table, food
WIFE (smirk): Funny... his phone didn't even light up.
END: Tag someone who wouldn't get dinner tonight 💀
""";
