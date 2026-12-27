* Analog Circuits SKY130, analogtobi_0703. See docs/source-audit.md.
.subckt port_at_0703 ib1 vdd vin1 vout1 vss
R1 vin1 vss 10k
R2 vdd vout1 10k
${prefix}3 ib1 vin1 vss vss ${nmos} ${width}
${prefix}4 vout1 ib1 vin1 vss ${nmos} ${mir}
.ends port_at_0703
