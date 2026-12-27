* Analog Circuits SKY130, analogtobi_0048. See docs/source-audit.md.
.subckt gap_at_0048 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vdd vdd ${pmos} ${mir}
R2 vdd vout1 10k
${prefix}3 vout1 vb1 vss vss ${nmos} ${width}
.ends gap_at_0048
