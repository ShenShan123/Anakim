* Analog Circuits SKY130, analogtobi_0181. See docs/source-audit.md.
.subckt gap_at_0181 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 ib1 vss ${nmos} ${width}
${prefix}2 n6 vin1 ib1 vss ${nmos} ${width}
C3 n6 vout1 1p
${prefix}4 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n6 vdd vdd ${pmos} ${mir}
.ends gap_at_0181
