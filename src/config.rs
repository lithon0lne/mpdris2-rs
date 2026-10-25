/// The configuration file format
//use clap::{ArgAction, Parser};
use argh::FromArgs;

#[derive(FromArgs, Debug)]
/// A daemon to expose MPRIS V2.1 D-Bus interface for mpd
pub struct Args {
    /// host address of MPD server.
    /// if not specified, addresses are tried in this order:
    /// 1. `MPD_HOST:MPD_PORT` (with `MPD_PORT` defaulting to 6600)
    /// 2. `$XDG_RUNTIME_DIR/mpd/socket`
    /// 3. `/run/mpd/socket` (if exists)
    /// 4. `localhost:MPD_PORT`
    ///
    /// can be a TCP address + port (i.e. localhost:6600), a socket path (i.e. /var/run/mpd/socket),
    /// or an abstract socket (i.e. @mpd_socket).
    /// socket path must be an absolute path, abstract sockets must start with `@`.
    #[argh(option, short = 'h')]
    pub host: Option<String>,
    /// verbose logging
    #[argh(switch, short = 'v')]
    pub verbose: bool,
    /// VERY verbose logging
    #[argh(switch, short = 'V')]
    pub trace: bool,
}

