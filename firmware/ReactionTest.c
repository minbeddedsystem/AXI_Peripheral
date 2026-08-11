#include "ReactionTest.h"

RT_state_e  RT_State;
uint32_t    RT_Led;
uint32_t    RT_StateLed;
uint32_t    RT_WaitMs;
uint32_t    RT_StartMs;
uint32_t    RT_ResultMs;

static uint32_t rt_rand(void)
{
    static uint32_t seed = 1;
    seed ^= (millis() + 1);
    seed ^= seed << 13;
    seed ^= seed >> 17;
    seed ^= seed << 5;
    return seed;
}

void ReactionTest_Init(void)
{
    LED_Init();
    FND_Init();
    Button_Init();
    LCD_Init(I2C0);

    RT_State    = RT_IDLE;
    RT_Led      = 0x01;
    RT_StateLed = 0;
    RT_WaitMs   = 0;
    RT_StartMs  = 0;
    RT_ResultMs = 0;

    LCD_SetCursor(I2C0, 0, 0);
    LCD_WriteString(I2C0, "Reaction Test  ");
    LCD_SetCursor(I2C0, 1, 0);
    LCD_WriteString(I2C0, "Press START!   ");
}

void ReactionTest_Execute(void)
{
    ReactionTest_RunTime();
    ReactionTest_ControlState();
    ReactionTest_ControlLed();
}

void ReactionTest_ControlState(void)
{
    uint8_t slave_buf[2];

    switch (RT_State)
    {
        case RT_IDLE:
            if (Button_GetState(&hbtnRunStop) == ACT_PUSHED) {
                RT_WaitMs  = 2000 + (rt_rand() % 3000);
                RT_StartMs = millis();

                LCD_Clear(I2C0);
                LCD_SetCursor(I2C0, 0, 0);
                LCD_WriteString(I2C0, "Get Ready...   ");
                LCD_SetCursor(I2C0, 1, 0);
                LCD_WriteString(I2C0, "               ");

                RT_State = RT_WAIT;
            }
            break;

        case RT_WAIT:
            if (Button_GetState(&hbtnRunStop) == ACT_PUSHED) {
                LCD_Clear(I2C0);
                LCD_SetCursor(I2C0, 0, 0);
                LCD_WriteString(I2C0, "Too Early! :(  ");
                LCD_SetCursor(I2C0, 1, 0);
                LCD_WriteString(I2C0, "Press CLEAR    ");
                RT_ResultMs = 9999;
                RT_State    = RT_RESULT;
                break;
            }
            if (millis() - RT_StartMs >= RT_WaitMs) {
                LCD_Clear(I2C0);
                LCD_SetCursor(I2C0, 0, 0);
                LCD_WriteString(I2C0, ">>> GO!!! <<<    ");
                LCD_SetCursor(I2C0, 1, 0);
                LCD_WriteString(I2C0, "Press BUTTON!!  ");

                RT_StartMs = millis();
                RT_State   = RT_GO;
            }
            break;

        case RT_GO:
            if (Button_GetState(&hbtnRunStop) == ACT_PUSHED) {
                RT_ResultMs = millis() - RT_StartMs;

                FND_SetNum(RT_ResultMs);

                ReactionTest_DispResult();

                slave_buf[0] = (uint8_t)((RT_ResultMs >> 8) & 0xFF);
                slave_buf[1] = (uint8_t)(RT_ResultMs & 0xFF);
                I2C_Write(I2C0, SLAVE_ADDR, slave_buf, 2);

                RT_State = RT_RESULT;
            }
            break;

        case RT_RESULT:
            if (Button_GetState(&hbtnClear) == ACT_PUSHED) {
                LCD_Clear(I2C0);
                LCD_SetCursor(I2C0, 0, 0);
                LCD_WriteString(I2C0, "Reaction Test  ");
                LCD_SetCursor(I2C0, 1, 0);
                LCD_WriteString(I2C0, "Press START!   ");
                RT_State = RT_IDLE;
            }
            break;

        default:
            RT_State = RT_IDLE;
            break;
    }
}

void ReactionTest_RunTime(void)
{
    static uint32_t prevTime = 0;
    uint32_t curTime = millis();

    if (curTime - prevTime < 10) return;
    prevTime = curTime;

    if (RT_State == RT_GO) {
        uint32_t elapsed = millis() - RT_StartMs;
        FND_SetNum(elapsed % 10000);
    }
}

void ReactionTest_DispResult(void)
{
    LCD_Clear(I2C0);
    LCD_SetCursor(I2C0, 0, 0);
    LCD_WriteString(I2C0, " Your Result:        ");
    LCD_SetCursor(I2C0, 1, 0);
    LCD_WriteInt(I2C0, RT_ResultMs);
    LCD_WriteString(I2C0, " ms            ");
}

void ReactionTest_ControlLed(void)
{
    switch (RT_State)
    {
        case RT_IDLE:
        case RT_WAIT:
        case RT_RESULT:
            ReactionTest_IdleLed();
            break;
        case RT_GO:
            ReactionTest_GoLed();
            break;
        default:
            break;
    }
}

void ReactionTest_IdleLed(void)
{
    RT_StateLed |=  (1 << RT_IDLE_LED);
    RT_StateLed &= ~(1 << RT_GO_LED);
    LED_WritePort8(LED_HIGH_GPIO, RT_StateLed);
}

void ReactionTest_GoLed(void)
{
    static uint32_t prevTime = 0;
    uint32_t curTime = millis();

    RT_StateLed &= ~(1 << RT_IDLE_LED);
    RT_StateLed |=  (1 << RT_GO_LED);
    LED_WritePort8(LED_HIGH_GPIO, RT_StateLed);

    if (curTime - prevTime < 100) return;
    prevTime = curTime;

    RT_Led = (RT_Led << 1) | (RT_Led >> 7);
    LED_WritePort8(LED_LOW_GPIO, RT_Led);
}
