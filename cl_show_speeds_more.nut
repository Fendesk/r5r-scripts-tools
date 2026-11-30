globalize_all_functions

// HUD CONFIGURATION :
const float HUD_POSITION_X   = 510.0  // Pixels from the left edge of the screen

const float HUD_POSITION_Y   = -100.0  // Pixels from the top edge of the screen

const float HUD_SCALE_WIDTH  = 1400.0 // Text box width (Scales font width)
const float HUD_SCALE_HEIGHT = 800.0  // Text box height (Scales line spacing)


struct {
    bool enabled = false
    float updateTick = 0

    // RUI display elements
    var ruiW = null
    var ruiA = null
    var ruiS = null
    var ruiD = null
    var ruiTotal = null
    var ruiVert = null
    var ruiBoost = null
    
    var hudTopology = null

    float maxSpeedRecord = 0.0
    float lastHorzSpeed = 0.0
    vector lastCamAngles = <0,0,0>
} file

void function show_speeds_init( float userTick = 0.01 )
{
    file.updateTick = userTick

    if( file.enabled ) {
        return
    }
    file.enabled = true
    printt( "Advanced Input Speed display with Tap-Strafe Stats initialised" )

    rui_setup()

    thread show_speeds()
}

void function show_speeds()
{
    printt( "Thread created" )
    while ( true )
    {
        rui_update()
        wait file.updateTick
    }
}

void function rui_setup()
{
    file.hudTopology = RuiTopology_CreatePlane( <HUD_POSITION_X, HUD_POSITION_Y, 0.0>, <HUD_SCALE_WIDTH, 0.0, 0.0>, <0.0, HUD_SCALE_HEIGHT, 0.0>, true )

    file.ruiTotal = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiTotal, "hintOffset", 0 )

    file.ruiBoost = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiBoost, "hintOffset", 1 )

    file.ruiVert = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiVert, "hintOffset", 2 )

    file.ruiW = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiW, "hintOffset", 3 )

    file.ruiS = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiS, "hintOffset", 4 )

    file.ruiA = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiA, "hintOffset", 5 )

    file.ruiD = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiD, "hintOffset", 6 )
}

void function rui_update()
{
    entity player = GetLocalViewPlayer()
    if ( !IsValid( player ) ) return


    vector velocity = player.GetVelocity()
    vector camAngles = player.EyeAngles()
    
    vector horzVelocity = <velocity.x, velocity.y, 0.0>
    float totalHorzSpeed = horzVelocity.Length()
    float verticalSpeed = velocity.z

    float acceleration = totalHorzSpeed - file.lastHorzSpeed
    
    // Delta Yaw
    float deltaYaw = fabs( camAngles.y - file.lastCamAngles.y )
    if ( deltaYaw > 180.0 ) deltaYaw = 360.0 - deltaYaw // Angular wrap correction

    // Variables save
    file.lastHorzSpeed = totalHorzSpeed
    file.lastCamAngles = camAngles

    // Record absolute maximum speed of the current session
    if ( totalHorzSpeed > file.maxSpeedRecord )
    {
        file.maxSpeedRecord = totalHorzSpeed
    }

    // Unit vectors based on screen camera orientation
    vector forwardVec = AnglesToForward( camAngles )
    forwardVec.z = 0.0
    if ( forwardVec.Length() > 0 )
        forwardVec = Normalize( forwardVec )

    vector rightVec = AnglesToRight( camAngles )
    rightVec.z = 0.0
    if ( rightVec.Length() > 0 )
        rightVec = Normalize( rightVec )


    float forwardSpeed = DotProduct( horzVelocity, forwardVec )
    float rightSpeed = DotProduct( horzVelocity, rightVec )

    float speedW = forwardSpeed > 0.0 ? forwardSpeed : 0.0
    float speedS = forwardSpeed < 0.0 ? -forwardSpeed : 0.0
    float speedD = rightSpeed > 0.0 ? rightSpeed : 0.0
    float speedA = rightSpeed < 0.0 ? -rightSpeed : 0.0

    float baseMaxSpeed = 299.0
    float additionalSpeed = 0.0
    if ( totalHorzSpeed > baseMaxSpeed )
    {
        additionalSpeed = totalHorzSpeed - baseMaxSpeed
    }

    string strW = speedW > 10.0 ? "[X]  " : "[ ]  "
    string strS = speedS > 10.0 ? "[X]  " : "[ ]  "
    string strA = speedA > 10.0 ? "[X]  " : "[ ]  "
    string strD = speedD > 10.0 ? "[X]  " : "[ ]  "

    string vertStatus = "stable"
    if ( verticalSpeed > 15.0 )
        vertStatus = "climb"
    else if ( verticalSpeed < -15.0 )
        vertStatus = "fall"

    if ( file.ruiTotal != null )
        RuiSetString( file.ruiTotal, "hintText", format( "horizontal: %.1f hu/s (max: %.1f)", totalHorzSpeed, file.maxSpeedRecord ) )

    if ( file.ruiBoost != null )
    {
    
        RuiSetString( file.ruiBoost, "hintText", format( "speed-boost: %.1f hu/s | accel: %+.1f | angle: %.1f°", additionalSpeed, acceleration, deltaYaw ) )
    }

    if ( file.ruiVert != null )
        RuiSetString( file.ruiVert, "hintText", format( "vertical (%s): %.1f hu/s", vertStatus, verticalSpeed ) )

    if ( file.ruiW != null )
        RuiSetString( file.ruiW, "hintText", format( "[W] %s forward: %.1f hu/s", strW, speedW ) )

    if ( file.ruiS != null )
        RuiSetString( file.ruiS, "hintText", format( "[S] %s backward: %.1f hu/s", strS, speedS ) )

    if ( file.ruiA != null )
        RuiSetString( file.ruiA, "hintText", format( "[A] %s left: %.1f hu/s", strA, speedA ) )

    if ( file.ruiD != null )
        RuiSetString( file.ruiD, "hintText", format( "[D] %s right: %.1f hu/s", strD, speedD ) )
}
