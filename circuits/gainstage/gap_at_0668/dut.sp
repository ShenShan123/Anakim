* Analog Circuits SKY130, analogtobi_0668. See docs/source-audit.md.
.subckt gap_at_0668 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
${prefix}2 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 ib1 vdd vdd ${pmos} ${mir}
.ends gap_at_0668
