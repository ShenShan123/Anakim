* Analog Circuits SKY130, analogtobi_0831. See docs/source-audit.md.
.subckt gap_at_0831 ib1 vdd vin1 vout1 vss
${prefix}1 ib1 n5 vss vss ${nmos} ${width}
${prefix}2 n5 vin1 vss vss ${nmos} ${mir}
${prefix}3 vout1 ib1 n5 vss ${nmos} ${mir}
R4 vdd vout1 10k
.ends gap_at_0831
