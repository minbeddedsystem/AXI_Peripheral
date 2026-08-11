#include "xil_printf.h"
#include "common/delay/delay.h"
#include "ap/ReactionTest.h"
#include "common/Interrupt/interrupt.h"
#include "HAL/TMR/TMR.h"
#include "HAL/I2C/I2C.h"
#include "driver/Button/Button.h"

int main()
{
    TMR_SetPSC(TMR0, 100 - 1);
    TMR_SetARR(TMR0, 1000 - 1);
    TMR_StartInterrupt(TMR0);
    TMR_StartTimer(TMR0);

    I2C_StartInterrupt(I2C0);
    SetupInterruptSystem();
    Button_Init();

    ReactionTest_Init();

    while (1) {
        ReactionTest_Execute();
    }
    return 0;
}
