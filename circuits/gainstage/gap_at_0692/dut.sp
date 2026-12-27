* Analog Circuits SKY130, analogtobi_0692. See docs/source-audit.md.
.subckt gap_at_0692 ib1 vdd vin1 vout1 vss
${prefix}1 vdd n5 ib1 vss ${nmos} ${width}
${prefix}2 vout1 vss ib1 vss ${nmos} ${mir}
R3 vin1 n5 10k
R4 vdd vout1 10k
.ends gap_at_0692
