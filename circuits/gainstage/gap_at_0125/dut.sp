* Analog Circuits SKY130, analogtobi_0125. See docs/source-audit.md.
.subckt gap_at_0125 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 ib1 vb1 n6 vss ${nmos} ${width}
${prefix}2 vout1 n6 vss vss ${nmos} ${mir}
${prefix}3 ib1 ib1 vss vss ${nmos} ${mir}
R4 vdd vout1 10k
C5 n6 vin1 1p
.ends gap_at_0125
