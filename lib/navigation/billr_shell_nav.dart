/// Maps [BottomNav] tab ids to [shellTabIndexProvider] indices.
int billrBottomNavToShellIndex(String id) {
  return switch (id) {
    'home' => 0,
    'bills' => 1,
    'insights' => 2,
    'settings' => 3,
    _ => 0,
  };
}
