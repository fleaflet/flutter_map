---
noRobotsIndex: true
tags:
  - tag: deprecated
    primary: true
---

# Attribution Widget

{% hint style="danger" icon="trash-clock" %}
## Replaced by [attribution-layers.md](attribution-layers.md "mention") since v8.4

This is to allow flutter\_map to decouple from the Material design system to ensure it remains design agnostic, and avoid depending on `pkg:material_ui` in the next version.

For more information about migration, see [#to-v8.4](../getting-started/new-in-v8.md#to-v8.4 "mention"). These widgets will be removed in the next breaking release.&#x20;
{% endhint %}

***

Before publishing your app to users, you should credit any sources you use, according to their Terms of Service.

There are two built in methods to provide attribution, `RichAttributionWidget` and `SimpleAttributionWidget`, but you can also build your own using a simple `Align` widget.

{% hint style="warning" %}
You must comply with the appropriate restrictions and terms of service set by your tile server. Failure to do so may lead to any punishment, at the tile server's discretion.

This library and/or the creator(s) are not responsible for any violations you make using this package.

_The OpenStreetMap Tile Server (as used above) ToS can be_ [_found here_](https://operations.osmfoundation.org/policies/tiles)_. Other servers may have different terms._
{% endhint %}

{% hint style="success" %}
Please consider crediting flutter\_map. It helps us to gain more awareness, which helps make this project better for everyone!
{% endhint %}

## `RichAttributionWidget`

{% embed url="https://pub.dev/documentation/flutter_map/latest/flutter_map/RichAttributionWidget-class.html" %}

An animated, interactive attribution layer that supports both logos/images (displayed permanently) and text (displayed in a popup controlled by an icon button adjacent to the logos).

It is heavily customizable (in both animation and contents), and designed to easily meet the needs of most ToSs out of the box.

<div align="center" data-full-width="false"><figure><img src="../.gitbook/assets/ClosedRichAttribution.png" alt="An icon and a button displayed over a map, in the bottom right corner"><figcaption><p>Closed <code>RichAttributionWidget</code></p></figcaption></figure> <figure><img src="../.gitbook/assets/OpenedRichAttribution.png" alt="A white box with attribution text displayed over a map" width="375"><figcaption><p>Opened <code>RichAttributionWidget</code>, as in the example app</p></figcaption></figure></div>

<pre class="language-dart"><code class="lang-dart">children: [
  RichAttributionWidget(
    attributions: [
<strong>      // Suggested attribution for the OpenStreetMap public tile server
</strong>      TextSourceAttribution(
        'OpenStreetMap contributors',
        onTap: () => launchUrl(Uri.parse('https://openstreetmap.org/copyright')),
      ),
    ],
  ),
],
</code></pre>

For more information about configuration and all the many options this supports, see the in-code API documentation.

## `SimpleAttributionWidget`

{% embed url="https://pub.dev/documentation/flutter_map/latest/flutter_map/SimpleAttributionWidget-class.html" %}

We also provide a more 'classic' styled box, similar to those found on many web maps. These are less customizable, but might be preferred over `RichAttributionWidget` for maps with limited interactivity.

<figure><img src="../.gitbook/assets/SimpleAttribution.png" alt=""><figcaption><p><code>SimpleAttributionWidget</code>, as in the example app</p></figcaption></figure>

```dart
children: [
  SimpleAttributionWidget(
    source: Text('OpenStreetMap contributors'),
  ),
],
```
