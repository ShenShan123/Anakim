* Analog Circuits SKY130, analogtobi_0522. See docs/source-audit.md.
.subckt port_at_0522 vdd vin1 vout1 vss
C1 vdd vout1 1p
${prefix}2 vout1 vin1 vss vss ${nmos} ${width}
R3 vdd vout1 10k
L4 vdd wireL4 1u
RL4 wireL4 vout1 1
.ends port_at_0522
