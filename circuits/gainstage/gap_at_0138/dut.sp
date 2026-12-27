* Analog Circuits SKY130, analogtobi_0138. See docs/source-audit.md.
.subckt gap_at_0138 ib1 vdd vin1 vout1 vss
${prefix}1 ib1 ib1 vss vss ${nmos} ${width}
${prefix}2 vdd n5 vout1 vss ${nmos} ${mir}
${prefix}3 vout1 ib1 vss vss ${nmos} ${mir}
C4 n5 vin1 1p
R5 vdd n5 10k
.ends gap_at_0138
