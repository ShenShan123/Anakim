* Analog Circuits SKY130, analogtobi_1021. See docs/source-audit.md.
.subckt port_at_1021 vdd vin1 vout1 vss
${prefix}1 vss vdd vout1 vin1 ${pmos} ${width}
${prefix}2 vss vdd vin1 vin1 ${pmos} ${mir}
.ends port_at_1021
