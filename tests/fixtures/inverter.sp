* CMOS inverter
.include "models.sp"
.param vdd=1.2
.subckt inv in out vdd vss
M0 out in vss vss nch w=1u l=180n
M1 out in vdd vdd pch w=2u l=180n
.ends inv
.tran 1p 10n
.end
