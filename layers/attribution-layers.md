---
tags:
  - tag: new
    primary: true
---

# Attribution Layers

Tile servers and data sources often require credit, known as attribution, to be shown to users in order to conform to their Terms of Service. flutter\_map provides two prebuilt options for easy attribution.

***

When using the prebuilt attribution layers, consider:

* Wrapping the layer in a `SafeArea` to ensure it is not blocked by platform insets (if necessary), particularly where the map is shown full screen
* Colouring is not inherited from any theme (such as a Material app), therefore:
  * Set the `MapOptions.backgroundColor` to an appropriate colour for the app, as this is also used as the default background colour
  * A foreground colour is automatically calculated to constrast with the background colour (unless overridden), which is supplied as a default text style to descendants and accessible via `DefaultTextStyle.of(context).style.color`
* Using `Text.rich` as the child of the attribution, which allows complex expression of text strings with varying styles and feedback in individual spans

## `SimpleAttributionLayer`

<figure><img src="../.gitbook/assets/Simple Attribution Layer.png" alt=""><figcaption><p>Simple attribution shown at <a href="https://demo.fleaflet.dev/crs_epsg3996">demo.fleaflet.dev/crs_epsg3996</a></p></figcaption></figure>

The simple attribution layer displays a classic style static attribution box, similar to the design used by Leaflet.js.

{% embed url="https://pub.dev/documentation/flutter_map/latest/flutter_map/SimpleAttributionLayer-class.html" %}

The default constructor displays a custom child. The `singleLink` constructor is a shortcut to display one string with an optional on-click callback, which also styles the text with an underline (if present) by default.

For example:

{% tabs %}
{% tab title="Default constructor" %}
{% code expandable="true" %}
```dart
SimpleAttributionLayer(
  builder: (context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: 'OpenStreetMap',
          style: TextStyle(
            decoration: TextDecoration.underline,
            decorationColor: DefaultTextStyle.of(context).style.color,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => launchUrl(
              Uri.parse('https://openstreetmap.org/copyright'),
            ),
        ),    
        const TextSpan(text: ' | Updated 2 hours ago'),
      ],
    ),
  ),
),
```
{% endcode %}
{% endtab %}

{% tab title="singleLink constructor" %}
```dart
SimpleAttributionLayer.singleLink(
  text: 'OpenStreetMap',
  onTap: () => launchUrl(
    Uri.parse('https://openstreetmap.org/copyright'),
  ),
),
```
{% endtab %}
{% endtabs %}

## `ExpandableAttributionLayer`

<div align="center"><figure><img src="../.gitbook/assets/Expandable Attribution Widget Collapsed Light.png" alt=""><figcaption><p>Collapsed expandable attribution shown in<br>light mode with adjacent custom logo</p></figcaption></figure> <figure><img src="../.gitbook/assets/Expandable Attribution Layer Expanded Dark.jpg" alt=""><figcaption><p>Expanded expandable attribution shown in<br>dark mode with adjacent custom logo</p></figcaption></figure></div>

The expandable attribution layer displays an animated attribution widget which can be collapsed or expanded, similar to the design used by MapLibre. It includes a tooltip for the toggle button.

{% embed url="https://pub.dev/documentation/flutter_map/latest/flutter_map/ExpandableAttributionLayer-class.html" %}

The layer is extensively customisable. By default, it is shown open for 3 seconds when initialised, and will collapse automatically when a gesture is performed on the map (unless those 3 initial seconds have not elapsed). The toggle button icon can be changed (by default it shows a simple 'i' icon [included with flutter\_map](#user-content-fn-1)[^1]), as well as the tooltip and/or tooltip text (by default it shows English text).

{% hint style="warning" %}
The default 3 seconds initial expansion period does NOT conform to the [attribution requirements for the public OpenStreetMap Tile Server](https://osmfoundation.org/wiki/Licence/Attribution_Guidelines#Interactive_maps), which requires 5 seconds.
{% endhint %}

For example:

{% code expandable="true" %}
```dart
SafeArea(
  child: ExpandableAttributionLayer(
    backgroundColor:
        Colors.primaries[Random().nextInt(Colors.primaries.length)],
    initialExpansionDuration: const Duration(seconds: 5),
    adjacentPersistentChild: SizedBox.square(
      dimension: 26,
      child: Image.asset('assets/icon.png'),
    ),
    expandedBuilder: (context) => Text.rich(
      maxLines: 1,
      softWrap: false,
      TextSpan(
        children: [
          const TextSpan(text: '© '),
          TextSpan(
            text: 'OpenStreetMap',
            style: TextStyle(
              decoration: TextDecoration.underline,
              decorationColor: DefaultTextStyle.of(context).style.color,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
              ),
          ),
          const TextSpan(text: ' contributors'),
        ],
      ),
    ),
  ),
),
```
{% endcode %}

[^1]: as a custom icon font
