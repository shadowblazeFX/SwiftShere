use crate::frb_generated::StreamSink;
use flutter_rust_bridge::{DartFnFuture, frb};
use localsend::model::discovery::DeviceType;
use localsend::model::transfer::FileDto;
use std::collections::HashSet;
use uuid::Uuid;

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PinConfig {
    pub pin: String,
    pub max_tries: u8,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ClientInfo {
    pub id: Uuid,
    pub alias: String,
    pub version: String,
    pub device_model: Option<String>,
    pub device_type: Option<DeviceType>,
    pub token: String,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ClientInfoWithoutId {
    pub alias: String,
    pub version: String,
    pub device_model: Option<String>,
    pub device_type: Option<DeviceType>,
    pub token: String,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct WsServerSdpMessage {
    pub peer: ClientInfo,
    pub session_id: String,
    pub sdp: String,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum WsServerMessage {
    Hello {
        client: ClientInfo,
        peers: Vec<ClientInfo>,
    },
    Join {
        peer: ClientInfo,
    },
    Update {
        peer: ClientInfo,
    },
    Left {
        peer_id: Uuid,
    },
    Offer(WsServerSdpMessage),
    Answer(WsServerSdpMessage),
    Error {
        code: u16,
    },
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum RTCStatus {
    SdpExchanged,
    Connected,
    PinRequired,
    TooManyAttempts,
    Declined,
    Sending,
    Finished,
    Error(String),
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct RTCFileError {
    pub file_id: String,
    pub error: String,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct RTCSendFileResponse {
    pub id: String,
    pub success: bool,
    pub error: Option<String>,
}

pub struct ProposingClientInfo {
    pub alias: String,
    pub version: String,
    pub device_model: Option<String>,
    pub device_type: Option<DeviceType>,
}

pub async fn connect(
    sink: StreamSink<WsServerMessage>,
    _uri: String,
    _info: ProposingClientInfo,
    _private_key: String,
    _on_connection: impl Fn(LsSignalingConnection) -> DartFnFuture<()>,
) {
    let _ = sink.add_error(anyhow::anyhow!("Offline LAN-only mode"));
}

pub struct LsSignalingConnection {}

impl LsSignalingConnection {
    pub async fn update_info(&self, _info: ClientInfoWithoutId) -> anyhow::Result<()> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }

    pub async fn send_offer(
        &self,
        _stun_servers: Vec<String>,
        _target: Uuid,
        _private_key: &str,
        _expecting_public_key: Option<ExpectingPublicKey>,
        _pin: Option<PinConfig>,
        _files: Vec<FileDto>,
    ) -> anyhow::Result<RTCSendController> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }

    pub async fn accept_offer(
        &self,
        _stun_servers: Vec<String>,
        _offer: WsServerSdpMessage,
        _private_key: &str,
        _expecting_public_key: Option<ExpectingPublicKey>,
        _pin: Option<PinConfig>,
    ) -> anyhow::Result<RTCReceiveController> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }
}

pub struct ExpectingPublicKey {
    pub public_key: String,
    pub kind: String,
}

pub struct RTCSendController {}

impl RTCSendController {
    pub async fn listen_status(&mut self, _sink: StreamSink<RTCStatus>) {}

    pub async fn listen_selected_files(&self) -> anyhow::Result<HashSet<String>> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }

    pub async fn listen_error(&mut self, _sink: StreamSink<RTCFileError>) {}

    pub async fn send_pin(&self, _pin: String) -> anyhow::Result<()> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }

    pub async fn send_file(&self, _file_id: String) -> anyhow::Result<RTCFileSender> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }
}

pub struct RTCFileSender {}

impl RTCFileSender {
    pub async fn send(&self, _data: Vec<u8>) -> anyhow::Result<()> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }
}

pub struct RTCReceiveController {}

impl RTCReceiveController {
    pub async fn listen_status(&self, _sink: StreamSink<RTCStatus>) {}

    pub async fn listen_files(&self) -> anyhow::Result<Vec<FileDto>> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }

    pub async fn send_pin(&self, _pin: String) -> anyhow::Result<()> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }

    pub async fn send_selection(&self, _selection: HashSet<String>) -> anyhow::Result<()> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }

    pub async fn decline(&self) -> anyhow::Result<()> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }

    pub async fn listen_error(&self, _sink: StreamSink<RTCFileError>) {}

    pub async fn listen_receiving(&self, _sink: StreamSink<RTCFileReceiver>) {}

    pub async fn send_file_status(&self, _status: RTCSendFileResponse) -> anyhow::Result<()> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }
}

pub struct RTCFileReceiver {
    file_id: String,
}

impl RTCFileReceiver {
    #[frb(sync)]
    pub fn get_file_id(&self) -> String {
        self.file_id.clone()
    }

    pub async fn receive(&self, _sink: StreamSink<Vec<u8>>) -> anyhow::Result<()> {
        Err(anyhow::anyhow!("Offline LAN-only mode"))
    }
}
