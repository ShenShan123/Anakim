* Analog Circuits SKY130, analogtobi_0332. See docs/source-audit.md.
.subckt gap_at_0332 ib1 vdd vin1 vout1 vss
${prefix}1 n5 vin1 vss vss ${nmos} ${width}
${prefix}2 ib1 n5 vss vss ${nmos} ${mir}
${prefix}3 vout1 ib1 n5 vss ${nmos} ${mir}
R4 vout1 vdd 10k
.ends gap_at_0332
