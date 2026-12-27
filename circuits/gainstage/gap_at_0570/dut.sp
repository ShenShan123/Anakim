* Analog Circuits SKY130, analogtobi_0570. See docs/source-audit.md.
.subckt gap_at_0570 vdd vin1 vin2 vout1 vout2 vss
R1 vdd n7 10k
R2 n6 n7 10k
R3 n10 n7 10k
R4 vdd vout2 10k
R5 vdd vout1 10k
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 vout1 vin2 n8 vss ${nmos} ${mir}
${prefix}8 vout2 vin1 n8 vss ${nmos} ${mir}
${prefix}9 vout2 vin2 n9 vss ${nmos} ${mir}
${prefix}10 vout1 vin1 n9 vss ${nmos} ${mir}
${prefix}11 n9 n10 vss vss ${nmos} ${mir}
${prefix}12 n8 n6 vss vss ${nmos} ${mir}
C13 vout2 n10 1p
C14 vout1 n6 1p
.ends gap_at_0570
