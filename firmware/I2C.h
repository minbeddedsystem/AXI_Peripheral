#ifndef SRC_HAL_I2C_I2C_H_
#define SRC_HAL_I2C_I2C_H_

#include <stdint.h>
#include "xparameters.h"

typedef struct {
    uint32_t CR;
    uint32_t DR;
    uint32_t ADDR;
    uint32_t SR;
} I2C_TypeDef_t;

#define I2C_BASEADDR    XPAR_I2C_MASTER_0_S00_AXI_BASEADDR
#define I2C0            ((I2C_TypeDef_t *)I2C_BASEADDR)

#define I2C_INTR_EN     (1 << 0)
#define I2C_CMD_START   (1 << 1)
#define I2C_CMD_STOP    (1 << 2)
#define I2C_CMD_WRITE   (1 << 3)
#define I2C_CMD_READ    (1 << 4)

#define I2C_SR_BUSY     (1 << 0)
#define I2C_SR_DONE     (1 << 1)
#define I2C_SR_NACK     (1 << 2)

void I2C_StartInterrupt(I2C_TypeDef_t *i2c);
void I2C_StopInterrupt(I2C_TypeDef_t *i2c);
void I2C_Start(I2C_TypeDef_t *i2c);
void I2C_Stop(I2C_TypeDef_t *i2c);
void I2C_WriteByte(I2C_TypeDef_t *i2c, uint8_t data);
uint8_t I2C_ReadByte(I2C_TypeDef_t *i2c);
void I2C_WaitDone(I2C_TypeDef_t *i2c);
void I2C_Write(I2C_TypeDef_t *i2c, uint8_t slave_addr,
               uint8_t *data, uint32_t len);

#endif
