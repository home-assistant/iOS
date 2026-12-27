import Foundation

/// Identifiers for the replies to `InteractiveImmediateMessages`, and for phone → watch one-way
/// messages emitted during an Assist session. Raw values cross the wire — never repurpose them.
public enum InteractiveImmediateResponses: String, CaseIterable {
    case pong
    case magicItemRowPressedResponse
    case pushActionResponse = "PushActionResponse"
    case assistPipelinesFetchResponse
    case assistAudioDataResponse
    /// Phone → watch: per-chunk acknowledgement of `assistAudioDataChunked`, carrying
    /// `{acknowledged, chunkIndex, totalChunks}`. The watch sends the next chunk only after
    /// receiving this, so audio streams with backpressure instead of flooding the session.
    case assistAudioChunkAck
    /// Phone → watch: reply to `assistAudioStreamStart`, `assistAudioStreamChunk` and
    /// `assistAudioStreamCancel`, carrying `AssistAudioStreamAckPayload`.
    case assistAudioStreamAck
    /// Phone → watch: the phone stopped listening to a stream, `AssistAudioStreamEndPayload` — the
    /// pipeline or the on-device recognizer heard the user stop speaking, or the run ended — so the
    /// watch stops recording without waiting for the user to submit.
    case assistAudioStreamStop
    /// Phone → watch: acknowledgement that an `assistTextInput` prompt was handed to the pipeline.
    /// The pipeline's own output follows through `assistIntentEndResponse` / `assistTTSResponse`.
    case assistTextInputAck
    case assistSTTResponse
    case assistIntentEndResponse
    /// Phone → watch: the response written so far, as `AssistTextResponsePayload`, while the
    /// pipeline streams it. Each one holds the whole text so far; `assistIntentEndResponse` ends it.
    case assistStreamedResponse
    /// Phone → watch: the run of a watch request ended, as `AssistRunEndPayload`. When the response
    /// was a question, the watch listens for the answer once it has spoken the response.
    case assistRunEnd
    case assistTTSResponse
    case assistOnDeviceTTS
    case assistError
    case watchConfigResponse
    case emptyWatchConfigResponse
    /// Phone → watch: reply to `watchConfigAvailableItems`, carrying the encoded
    /// `WatchConfigAvailableItems` (the items the user can add, grouped by server).
    ///
    /// - Note: Deprecated wire flow — see `InteractiveImmediateMessages.watchConfigAvailableItems`.
    case watchConfigAvailableItemsResponse
    /// Phone → watch: reply to the `watchDatabaseMirror` start request, carrying `{transferId,
    /// totalChunks, totalBytes}` so the watch can pull the chunks in order and show progress.
    case watchDatabaseMirrorResponse
    /// Phone → watch: reply to `watchDatabaseMirrorChunk`, carrying `{index, chunkData}` for the
    /// requested chunk of the encoded `WatchDatabaseMirror`.
    case watchDatabaseMirrorChunkResponse
    /// Phone → watch: reply to `serversConfigSync`, carrying the servers (and any client
    /// certificates) inline.
    case serversConfigSyncResponse
    /// Phone → watch: acknowledgement that the client-certificate import screen will be presented.
    case clientCertImportRequestResponse
    /// Phone → watch: reply to `vacuumCleanableAreas`, carrying `{areas}` — the id and name of each
    /// area the vacuum has segments mapped to, already resolved against the phone's area registry.
    /// An empty list means the vacuum supports cleaning by area but nothing has been mapped yet.
    case vacuumCleanableAreasResponse
    /// Phone → watch: reply to `httpRequest`, carrying a `WatchHTTPResponsePayload` — either the
    /// server's own status/headers/body, or why the phone couldn't produce one.
    case httpRequestResponse
    /// Watch → phone: reply to `watchSignIn`, `WatchSignInPayload`.
    case watchSignInResponse
    /// Watch → phone: reply to `watchSignInStates`, with what `WatchContext.signIn` has under the same key.
    case watchSignInStatesResponse
}
