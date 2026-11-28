# qTrek.bas

<img src="https://github.com/strathausen/qtrek.bas/blob/master/capture/qtrek-demo.gif" width="100%" />

While throwing away some old stuff,
I found these floppy disks
containing some old code in QBasic and Pascal.
I did not recognize any of these files,
but they had my name in them,
so they must have been written
by the 15-year-old me
in the late nineties.

An interesting is this one:
a Star Trek themed game written in QBasic
with all the sins a programmer could ever commit.

I did the graphics with another program written in
QBasic, an editor that let's you put pixels and
change their colour.
I may publish that one as well some day.

## Setup

To play the game in DOSBox with QBasic 1.1,
edit the last lines of the file `dosbox.conf`
and run `dosbox` from the root folder of this project.

It also compiles unchanged with [QB64 Phoenix Edition](https://github.com/QB64-Phoenix-Edition/QB64pe),
which runs natively on Windows, macOS and Linux:

    qb64pe -x qtrek.bas -o qtrek
    ./qtrek

## Keybindings

Navigation: arrow keys

Weapons: `h` phaser (fast, weak), `g` plasma, `n` photon torpedo (slow, strong)

Other: `s` sound on/off, `p` pause, `Esc` back to the title screen / quit

## Gameplay

You need to destroy enemy ships.
Faster weapons are weaker.
You get punished for wasting shots and for letting enemies slip past.

The enemy fires back. Getting hit or ramming the enemy costs shields;
when they run out, the game is over.
Every 5 kills you reach the next level: the enemy gets faster
and fires more often, kills are worth more,
and your shields get a field repair.
The high score is saved in `QTREK.HI`.

## To do

- It could run in the browser https://github.com/dreamlayers/em-dosbox/

Contributions are welcome.

## Legal stuff

Please note that Star Trek is a trademark of Paramount pictures
whereas QBasic belongs to Microsoft.
