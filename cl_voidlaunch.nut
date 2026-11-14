globalize_all_functions

// =========================================================================
// HUD CONFIGURATION
// =========================================================================
const float HUD_POSITION_X   = 510.0  
const float HUD_POSITION_Y   = 300.0  

const float HUD_SCALE_WIDTH  = 1400.0 
const float HUD_SCALE_HEIGHT = 800.0  
// =========================================================================

struct {
    bool enabled = false
    float updateTick = 0.01 

    // Les 4 slots RUI pour un affichage 100% vertical et hauteur
    var ruiStatus = null
    var ruiVert = null
    var ruiHeight = null
    var ruiHeightMax = null
    
    var hudTopology = null

    // Variables de tracking physiques
    float maxVerticalPeak = 0.0
    float maxHeightFromGround = 0.0
} file

void function start_void_tracker()
{
    if( file.enabled ) {
        return
    }
    file.enabled = true
    printt( "Vertical Void Launch Tracker initialised" )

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

    // Configuration épurée à 4 lignes
    file.ruiStatus = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiStatus, "hintOffset", 0 )

    file.ruiVert = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiVert, "hintOffset", 1 )

    file.ruiHeight = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiHeight, "hintOffset", 2 )

    file.ruiHeightMax = RuiCreate( $"ui/tutorial_hint_line.rpak", file.hudTopology, RUI_DRAW_HUD, 0 )
    RuiSetInt( file.ruiHeightMax, "hintOffset", 3 )
}

void function rui_update()
{
    entity player = GetLocalViewPlayer()
    if ( !IsValid( player ) ) return

    // Extraction des vecteurs physiques du moteur
    vector velocity = player.GetVelocity()
    vector playerOrigin = player.GetOrigin()
    
    float verticalSpeed = velocity.z
    float totalHorzSpeed = <velocity.x, velocity.y, 0.0>.Length()

    // =========================================================================
    // CALCUL DE HAUTEUR PAR RAPPORT AU SOL (Raycast)
    // =========================================================================
    vector traceStart = playerOrigin
    vector traceEnd = playerOrigin - <0.0, 0.0, 4000.0> 
    TraceResults traceResult = TraceLine( traceStart, traceEnd, player, TRACE_MASK_PLAYERSOLID )
    
    float currentHeight = playerOrigin.z - traceResult.endPos.z
    if ( currentHeight < 0.0 ) currentHeight = 0.0

    // =========================================================================
    // CAPTURE DES HIGHEST PEAKS
    // =========================================================================
    bool isTechActive = false
    if ( fabs( verticalSpeed ) > 400.0 ) 
    {
        isTechActive = true
    }

    // Capture et verrouille la vitesse verticale maximale absolue de montée
    if ( verticalSpeed > file.maxVerticalPeak )
    {
        file.maxVerticalPeak = verticalSpeed
    }

    // Capture l'altitude maximale atteinte par rapport au sol
    if ( currentHeight > file.maxHeightFromGround )
    {
        file.maxHeightFromGround = currentHeight
    }

    // Reset uniquement de l'altitude crête quand on est immobile au sol pour le saut suivant
    if ( currentHeight <= 1.0 && totalHorzSpeed < 50.0 )
    {
        file.maxHeightFromGround = 0.0
    }

    // Statut de déplacement vertical
    string vertStatus = "stable"
    if ( verticalSpeed > 15.0 )
        vertStatus = "climb"
    else if ( verticalSpeed < -15.0 )
        vertStatus = "fall"

    // =========================================================================
    // HUD RENDERING (100% DISCRETE VERTICAL FOCUS)
    // =========================================================================
    if ( file.ruiStatus != null )
        RuiSetString( file.ruiStatus, "hintText", format( "Tech Statut: %s", isTechActive ? "void launch" : "tracking movement" ) )

    if ( file.ruiVert != null )
        RuiSetString( file.ruiVert, "hintText", format( "vertical speed (%s): %.1f hu/s | peak: %.1f hu/s", vertStatus, verticalSpeed, file.maxVerticalPeak ) )

    if ( file.ruiHeight != null )
        RuiSetString( file.ruiHeight, "hintText", format( "current height: %.1f hu", currentHeight ) )

    if ( file.ruiHeightMax != null )
        RuiSetString( file.ruiHeightMax, "hintText", format( "peak launch height: %.1f hu", file.maxHeightFromGround ) )
}
