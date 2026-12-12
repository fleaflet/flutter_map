import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_example/misc/tile_providers.dart';
import 'package:flutter_map_example/plugins/zoombuttons_plugin.dart';
import 'package:flutter_map_example/widgets/drawer/menu_drawer.dart';
import 'package:latlong2/latlong.dart';

class MapInsideListViewPage extends StatefulWidget {
  static const String route = '/map_inside_listview';

  const MapInsideListViewPage({super.key});

  @override
  State<MapInsideListViewPage> createState() => _MapInsideListViewPageState();
}

class _MapInsideListViewPageState extends State<MapInsideListViewPage> {
  bool _cooperativeGestures = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map inside ListView')),
      drawer: const MenuDrawer(MapInsideListViewPage.route),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: ListView(
          scrollDirection: Axis.vertical,
          children: [
            Card(
              child: SwitchListTile(
                title: const Text('Cooperative gestures'),
                subtitle: Text(
                  _cooperativeGestures
                      ? 'Use one finger to scroll the page, two fingers to move the map, and Ctrl/Cmd + scroll to zoom.'
                      : 'Scrolling inside the map does not scroll the ListView',
                ),
                value: _cooperativeGestures,
                onChanged: (value) =>
                    setState(() => _cooperativeGestures = value),
              ),
            ),
            SizedBox(
              height: 300,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: const LatLng(51.5, -0.09),
                  initialZoom: 5,
                  interactionOptions: InteractionOptions(
                    cooperativeGestures: _cooperativeGestures,
                  ),
                ),
                children: [
                  const PrimaryTileLayer(),
                  const FlutterMapZoomButtons(
                    minZoom: 4,
                    maxZoom: 19,
                    mini: true,
                    padding: 10,
                    alignment: Alignment.bottomLeft,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 500),
            const Card(child: ListTile(title: Text('look at that scrolling'))),
          ],
        ),
      ),
    );
  }
}
