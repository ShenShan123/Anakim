* Analog Circuits SKY130, analogtobi_0132. See docs/source-audit.md.
.subckt gap_at_0132 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
R2 vin1 vout1 10k
${prefix}3 vout1 vin1 ib1 vdd ${pmos} ${mir}
C4 ib1 vss 1p
.ends gap_at_0132
