# Forest change map in Google Earth Engine

Coffee leaf rust is a disease that makes coffee trees lose their leaves. I made this map to see if satellite images could show changes in the forest around coffee villages in Chiapas, Mexico.

The script compares Landsat 8 images from September to December 2015 with images from the same months in 2016.

![Google Earth Engine with the script on top and a satellite map of the Chiapas highlands below, where pink areas show a change in vegetation](gee-chiapas-ndvi.jpg)

## How to run it

1. Sign up for [Google Earth Engine](https://earthengine.google.com/). It is free for research and teaching.
2. Open the [Code Editor](https://code.earthengine.google.com/).
3. Copy everything in `forest_change.js`, paste it into the editor, and click **Run**.
4. Open the **Layers** menu on the map to turn each layer on and off.

To study a different place, change the coordinates in `point` and `region` near the top.

## What it measures

| Measure | What it tells you |
|---|---|
| NDVI | How green the land is |
| NBR | Loss of vegetation. It was made to find burned areas |
| NDFI | Damage inside a forest, even if the trees are still standing |

NDFI takes the most work. Each pixel in the image covers 30 by 30 meters, so it is usually a mix of leaves, dead wood, and soil. The script first estimates how much of each is in the pixel, and then uses that to calculate the index.

The map sorts the changes into groups such as "logging" and "deforestation". Those come from cutoffs in the numbers, so use them to decide where to look closer, not as proof of what happened on the ground.

## Credit

I adapted this script from two chapters of [*Cloud-Based Remote Sensing with Google Earth Engine*](https://doi.org/10.1007/978-3-031-26588-4), which is a free textbook and the best place to learn how this works:

- [Forest Degradation and Deforestation](https://doi.org/10.1007/978-3-031-26588-4_49) by Souza, Tenneson, Dilger, Wespestad, and Bullock
- [Change Detection](https://doi.org/10.1007/978-3-031-26588-4_16) by Tenneson, Dilger, Wespestad, Zutta, Nicolau, Dyson, and Paz

The book is licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), and so is this script. If you use it, please credit them too.
