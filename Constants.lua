local addonName, WM = ...

WM.VERSION = "2.0.0-alpha7"

WM.SPELL = {
    AUTO_SHOT = 75,
    STEADY_SHOT = 34120,
    RAPTOR_STRIKE = 27014,
}

WM.ACTION = {
    IDLE = "IDLE",
    SYNC = "FIRE AUTO",
    STEADY = "STEADY",
    WEAVE = "MOVE IN",
    RAPTOR = "RAPTOR",
    BACK = "MOVE OUT",
    WAIT = "WAIT AUTO",
    STAY = "STAY RANGE",
}

WM.DEFAULTS = {
    enabled = true,
    locked = false,
    debug = false,
    showDetails = true,

    point = "CENTER",
    relativePoint = "CENTER",
    x = 0,
    y = 125,
    scale = 1.0,

    moveInTime = 0.52,
    moveOutTime = 0.52,
    safetyTime = 0.10,
    latencyTime = 0.06,
    allowedClip = 0.45,
    steadyCastTime = 1.50,

    calibrationEnabled = true,
    calibrationMinSamples = 3,
    calibrationMoveIn = nil,
    calibrationMoveOut = nil,
    calibrationInSamples = 0,
    calibrationOutSamples = 0,

    decisionHold = 0.08,
    meleeEnterDebounce = 0.10,
    meleeLeaveDebounce = 0.04,
    raptorAttemptWindow = 1.20,
    fallbackFlightTime = 0.20,
    fallbackLockout = 0.70,
}
