* Analog Circuits SKY130, analogtobi_0584. See docs/source-audit.md.
.subckt port_at_0584 ib1 ib2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n8 vin2 ib2 vss ${nmos} ${width}
${prefix}2 n11 vin1 ib2 vss ${nmos} ${mir}
${prefix}3 vout1 vin2 n9 vss ${nmos} ${mir}
${prefix}4 vout2 vin1 n9 vss ${nmos} ${mir}
${prefix}5 vout2 vin2 n10 vss ${nmos} ${mir}
${prefix}6 vout1 vin1 n10 vss ${nmos} ${mir}
${prefix}7 n10 n11 ib1 vss ${nmos} ${mir}
${prefix}8 n9 n8 ib1 vss ${nmos} ${mir}
C9 vout2 vss 1p
C10 vss vout1 1p
L11 vdd wireL11 5n
RL11 wireL11 vout2 1
L12 vdd wireL12 5n
RL12 wireL12 vout1 1
R13 vdd n11 10k
R14 vdd n8 10k
.ends port_at_0584
