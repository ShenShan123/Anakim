* Analog Circuits SKY130, analogtobi_0043. See docs/source-audit.md.
.subckt port_at_0043 vdd vin1 vout1 vss
R1 vin1 vout1 10k
R2 vdd vout1 10k
${prefix}3 vout1 vin1 vss vss ${nmos} ${width}
.ends port_at_0043
