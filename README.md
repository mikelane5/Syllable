## Syllable 1.0 ##

Syllable places MIDI notes / lyric text events in vocal MIDI tracks (PART VOCALS, HARM1 etc). It also has options to help manage workflow and edit lyric files. 

The app assumes that you have hyphenated lyrics in your text file with the @ symbol for each new line. If you do not use the @ symbol for each new line the GUI will become unmanagable.

<img width="800" height="600" alt="Syllable" src="https://github.com/user-attachments/assets/2275ee0c-23ee-4968-b53c-e81ab3848daf" />

## **Requirements**  
The simplest way to get scripts working in Reaper is to follow the Milohax Reaper setup guide here: https://guides.milohax.org/en/charting/reaper/. This guide includes installing the SWS Extensions and includes the other files that you need.
Otherwise you need to install SWS Extensions, ReaPack, and Realmgui manually. Note: You can install RealmGui via ReaPack.
https://sws-extension.org/
https://reapack.com/

## File Manager ## 

Click the **Load** button to load your prepared lyrics into the app. Click **Reload** to reload the current lyrics when changes have been made to the source lyric file. Click **Edit** to open the current lyric file for editing.

<img width="800" height="125" alt="File Manager" src="https://github.com/user-attachments/assets/37715733-eefc-4e61-904d-f91d2a4d6fa9" />

## Navigation ##

The current song lyrics are displayed line by line. (In your lyric text file the @ symbol signifies the start of each line). 

Use the **Previous** and **Next** buttons to navigate between lines of lyrics. Click **Jump** to skip forward to the nest un-authored line of lyrics. Click **Refresh** to refresh the displayed lyrics when an updated text file has been re-loaded. 

Click each lyric syllable to place MIDI notes / lyrics at the current cursor position. The app defaults to placing lyric text events - this is because I use the app with Spectracular and place notes manually before adding lyrics to them in real time as I author. Users can choose to place MIDI notes, MIDI notes and lyrics, and lyrics (depending on their workflow). 

**Note**: Slide notes are displayed in red buttons as they are added to the project. They are displayed at the end of each line if they are not a part of the original text file.

<img width="799" height="183" alt="Navigation" src="https://github.com/user-attachments/assets/a94dc188-dc79-473a-83f6-3890f137d37e" />

## Lyric Types, Add Slide, and Timeline Selection ##

The **Pitched**, **Non-Pitched #** and **Non-Pitched ^** buttons alter selected text events. So you can select text events and toggle them between these three states with these buttons. 

The *Add Slide +** button adds a slide text event at the current cursor position. 

**Create Selection** is used in conjunction with the Sepctracular app. It creates a selection of 2 measures from the current cursor position.

<img width="800" height="70" alt="Lyric Types" src="https://github.com/user-attachments/assets/9ad78770-dd70-4e12-bfd2-30239f033ba7" />

## Playback Speed and Note / Lyric Placement Options ##

The default playback speed is set at **1.0**. Click **0.5** to halve playback speed (useful for some workflows). 

The options for note and lyric placement are: **MIDI Only**, **MIDI + Lyrics** and **Lyrics Only**. Lyrics Only is the default selection - choose the option that best suits your workflow. 

<img width="800" height="65" alt="Playback" src="https://github.com/user-attachments/assets/46808665-33d3-4c24-bedb-24fd8b84a2ee" />

## Bulk Insert ##

Bulk insert is used to place all of the syllables in the current line. Placement options are 1/16, 1/8, 1/4, and 1/2 note steps. 1/4 notes are the default option. 

<img width="800" height="65" alt="Bulk Insert" src="https://github.com/user-attachments/assets/8d2e3846-7da9-48f0-8d0f-0417258e1023" />

## Character Animation Text Events ##

The options for character animation text events are: **Idle Realtime**, **Idle**, **Idle Intense**, **Play**, **Mellow** and **Intense**.

## Installation
**Note**: This app reqiures a modern version of Reaper to run. 

Download and extract files to your Reaper Scripts folder (C:\Users\<username>\AppData\Roaming\REAPER\Scripts\Syllable).

**Note**: You need to have hidden items enabled in **File Explorer** to access the AppData folder. In File Explorer click **View** > **Show** > **Hidden Items**. 

<img width="815" height="550" alt="File Explorer" src="https://github.com/user-attachments/assets/def2e172-f8aa-46ac-a895-2d60cf474e55" />

In Reaper, click **Actions** > **Show action list**.

In the **Actions** window Click the **New action** button, then click **Load ReaScript**.

<img width="617" height="482" alt="Load ReaScript" src="https://github.com/user-attachments/assets/71760608-df0c-4fe3-8e26-1ed3ca8aad98" />

Browse to C:\Users\<username>\AppData\Roaming\REAPER\Scripts\Syllable. Select **Syllable.lua** and then click the **Open** button.

In the **Actions** window, select **Script: Syllable.lua** from the list. Click the **Add** button. The **Keyboard/MIDI/OSC Input** window will open. Choose a hotkey for the application if needed.

<img width="922" height="437" alt="Reaper Hotkey" src="https://github.com/user-attachments/assets/b0ffb8c3-6aeb-4657-8f70-b730c37e0154" />

Click the **Close** button in the **Actions** window.

Installation is now complete.

