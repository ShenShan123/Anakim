* Analog Circuits SKY130, analogtobi_0689. See docs/source-audit.md.
.subckt gap_at_0689 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 n5 vss vss ${nmos} ${width}
${prefix}2 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 ib1 vdd vdd ${pmos} ${mir}
C4 vout1 vss 1p
R5 n5 vin1 10k
.ends gap_at_0689
