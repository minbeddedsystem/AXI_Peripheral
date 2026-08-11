#include "interrupt.h"
#include "../delay/delay.h"
#include "../../driver/FND/FND.h"
#include "../../driver/LED/LED.h"
#include "../../HAL/I2C/I2C.h"

#include "xparameters.h"
#include "xintc.h"
#include "xil_exception.h"

XIntc IntrController;

void TMR_ISR(void *CallbackRef)
{
    FND_Execute();
    incTick();
}

void I2C_ISR(void *CallbackRef)
{

}

int SetupInterruptSystem(void)
{
    int status;

    status = XIntc_Initialize(&IntrController, INTC_DEV_ID);
    if (status != XST_SUCCESS) return XST_FAILURE;

    status = XIntc_Connect(&IntrController, TMR_VEC_ID,
                           (XInterruptHandler)TMR_ISR, (void *)0);
    if (status != XST_SUCCESS) return XST_FAILURE;

    status = XIntc_Connect(&IntrController, I2C_VEC_ID,
                           (XInterruptHandler)I2C_ISR, (void *)0);
    if (status != XST_SUCCESS) return XST_FAILURE;

    status = XIntc_Start(&IntrController, XIN_REAL_MODE);
    if (status != XST_SUCCESS) return XST_FAILURE;
    XIntc_Enable(&IntrController, TMR_VEC_ID);
    XIntc_Enable(&IntrController, I2C_VEC_ID);
    
    Xil_ExceptionInit();
    Xil_ExceptionRegisterHandler(XIL_EXCEPTION_ID_INT,
                                 (Xil_ExceptionHandler)XIntc_InterruptHandler,
                                 &IntrController);
    Xil_ExceptionEnable();

    return XST_SUCCESS;
}
