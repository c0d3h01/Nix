{
  # sched_ext scheduler, managed by scx-loader (switch at runtime with `scxctl`).
  services.scx-loader = {
    enable = false;
    config.default_sched = "scx_beerland";
  };
}
