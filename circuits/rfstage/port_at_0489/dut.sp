* Analog Circuits SKY130, analogtobi_0489. See docs/source-audit.md.
.subckt port_at_0489 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
R2 vdd vout1 10k
R3 vin1 vss 10k
${prefix}4 vin1 vb1 vout1 vdd ${pmos} ${mir}
.ends port_at_0489
