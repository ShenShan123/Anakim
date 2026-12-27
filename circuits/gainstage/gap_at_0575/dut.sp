* Analog Circuits SKY130, analogtobi_0575. See docs/source-audit.md.
.subckt gap_at_0575 vdd vin1 vout1 vout2 vss
C1 vout2 vss 1p
C2 vss vout1 1p
L3 vdd wireL3 1u
RL3 wireL3 vout2 1
L4 vdd wireL4 1u
RL4 wireL4 vout1 1
${prefix}5 n5 vin1 vss vss ${nmos} ${width}
${prefix}6 vout2 vout1 n5 vss ${nmos} ${mir}
${prefix}7 vout1 vout2 n5 vss ${nmos} ${mir}
.ends gap_at_0575
