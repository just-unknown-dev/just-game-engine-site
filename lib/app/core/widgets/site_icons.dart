import 'package:flutter/material.dart';

import '../constants/site_icon.dart';

export '../constants/site_icon.dart';

/// The Material icon of each [SiteIcon].
extension SiteIconData on SiteIcon {
  IconData get data => switch (this) {
    SiteIcon.accessibility => Icons.accessibility_new_rounded,
    SiteIcon.accountTree => Icons.account_tree_outlined,
    SiteIcon.autoAwesome => Icons.auto_awesome_outlined,
    SiteIcon.category => Icons.category_outlined,
    SiteIcon.designServices => Icons.design_services_outlined,
    SiteIcon.directionsRun => Icons.directions_run_rounded,
    SiteIcon.emojiEvents => Icons.emoji_events_outlined,
    SiteIcon.emojiPeople => Icons.emoji_people_rounded,
    SiteIcon.flag => Icons.flag_outlined,
    SiteIcon.flutterDash => Icons.flutter_dash,
    SiteIcon.forum => Icons.forum_outlined,
    SiteIcon.graphicEq => Icons.graphic_eq_rounded,
    SiteIcon.gridOn => Icons.grid_on_rounded,
    SiteIcon.hub => Icons.hub_outlined,
    SiteIcon.inventory => Icons.inventory_2_outlined,
    SiteIcon.layers => Icons.layers_outlined,
    SiteIcon.manageSearch => Icons.manage_search_rounded,
    SiteIcon.map => Icons.map_outlined,
    SiteIcon.movieFilter => Icons.movie_filter_outlined,
    SiteIcon.playCircle => Icons.play_circle_outline_rounded,
    SiteIcon.power => Icons.power_settings_new_rounded,
    SiteIcon.psychology => Icons.psychology_outlined,
    SiteIcon.rocketLaunch => Icons.rocket_launch_outlined,
    SiteIcon.save => Icons.save_outlined,
    SiteIcon.sell => Icons.sell_outlined,
    SiteIcon.speed => Icons.speed_rounded,
    SiteIcon.sportsBasketball => Icons.sports_basketball_outlined,
    SiteIcon.sportsEsports => Icons.sports_esports_outlined,
    SiteIcon.taskAlt => Icons.task_alt_rounded,
    SiteIcon.terminal => Icons.terminal_rounded,
    SiteIcon.translate => Icons.translate_rounded,
    SiteIcon.videocam => Icons.videocam_outlined,
    SiteIcon.viewInAr => Icons.view_in_ar_outlined,
    SiteIcon.viewTimeline => Icons.view_timeline_outlined,
    SiteIcon.wifi => Icons.wifi_rounded,
  };
}
