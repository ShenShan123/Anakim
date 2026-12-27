* Analog Circuits SKY130, analogtobi_0200. See docs/source-audit.md.
.subckt gap_at_0200 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 n5 vss ${nmos} ${width}
${prefix}2 n5 vin1 vss vss ${nmos} ${mir}
R3 vout1 n5 10k
R4 vdd vout1 10k
.ends gap_at_0200
