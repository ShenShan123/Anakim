* Analog Circuits SKY130, analogtobi_0186. See docs/source-audit.md.
.subckt gap_at_0186 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 vin1 vss ${nmos} ${width}
${prefix}2 vin1 ib1 vss vss ${nmos} ${mir}
${prefix}3 ib1 ib1 vss vss ${nmos} ${mir}
C4 ib1 vss 1p
R5 vdd vout1 10k
.ends gap_at_0186
