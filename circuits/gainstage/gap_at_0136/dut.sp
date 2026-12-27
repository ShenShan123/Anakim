* Analog Circuits SKY130, analogtobi_0136. See docs/source-audit.md.
.subckt gap_at_0136 ib1 vb1 vdd vin1 vout1 vss
R1 n8 vin1 10k
R2 vdd vout1 10k
${prefix}3 ib1 vb1 n7 vss ${nmos} ${width}
${prefix}4 n6 ib1 vss vss ${nmos} ${mir}
${prefix}5 n7 ib1 vss vss ${nmos} ${mir}
${prefix}6 vout1 vb1 n6 vss ${nmos} ${mir}
C7 n6 n8 1p
.ends gap_at_0136
