# Location reference data — audit inventory

## Evidence boundary

No village, city, tehsil, district, or other printed location table was found. No complete master data is transcribed here.

## Current code observations

The previous hard-coded tehsil/district choices and fixed `Madhya Pradesh (M.P.)` state have been removed. `LocationMasterData` models states, districts by state, tehsils by district, cities by district, and villages by city. Default master data is empty and the registration controller accepts explicitly supplied master data. With no configuration, the location step cannot pass.

Registration has separate village/town/colony and city selections backed by the master-data model, plus address, PIN, state, district, and tehsil fields. No approved master data is loaded in this workspace. No source-backed location matching restriction is configured.

Do not add or normalize entries from general geographic knowledge. Transcribe the original printed tables when available.
