* Analog Circuits SKY130, analogtobi_0479. See docs/source-audit.md.
.subckt port_at_0479 ib1 vdd vin1 vout1 vout2 vss
R1 vdd n7 10k
R2 vdd vout1 10k
R3 vdd vout2 10k
R4 n6 vin1 10k
R5 vout2 ib1 10k
${prefix}6 n7 ib1 vss vss ${nmos} ${width}
${prefix}7 vout1 n7 vss vss ${nmos} ${mir}
${prefix}8 vout2 vout1 vss vss ${nmos} ${mir}
C9 ib1 n6 1p
.ends port_at_0479
