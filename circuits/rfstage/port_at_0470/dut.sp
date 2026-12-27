* Analog Circuits SKY130, analogtobi_0470. See docs/source-audit.md.
.subckt port_at_0470 ib1 vdd vin1 vout1 vss
R1 n7 vss 10k
R2 n5 vss 10k
R3 vin1 n6 10k
L4 vdd wireL4 5n
RL4 wireL4 vout1 1
C5 ib1 vss 1p
C6 n6 n5 1p
${prefix}7 ib1 ib1 n7 vss ${nmos} ${width}
${prefix}8 vout1 ib1 n5 vss ${nmos} ${mir}
.ends port_at_0470
