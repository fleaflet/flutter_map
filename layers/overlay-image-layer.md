# Overlay Image Layer

You can overlay images on the map (for example, town or floor plans) using `OverlayImageLayer` and `OverlayImage`s or `RotatedOverlayImage`s.

<figure><img src="../.gitbook/assets/ExampleImageOverlay.png" alt=""><figcaption><p>Example <code>RotatedOverlayImage</code></p></figcaption></figure>

{% embed url="https://pub.dev/documentation/flutter_map/latest/flutter_map/OverlayImageLayer-class.html" %}

{% embed url="https://pub.dev/documentation/flutter_map/latest/flutter_map/BaseOverlayImage-class.html" %}

```dart
OverlayImageLayer(
  overlayImages: [
    OverlayImage( // Unrotated
      bounds: LatLngBounds(
        LatLng(45.3367881884556, 14.159452282322459),
        LatLng(45.264129635422826, 14.252585831779033),
      ),
      imageProvider: NetworkImage(),
    ),
  ],
),
```

## Rotation & Skewing

`RotatedOverlayImage` supports rotation and parallelogram skewing, by accepting 3 points instead of 2.

To calculate a rotation without skewing, given a center and a 3rd corner, see [https://stackoverflow.com/a/78064659/11846040](https://stackoverflow.com/a/78064659/11846040).
