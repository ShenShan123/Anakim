* Analog Circuits SKY130, analogtobi_0702. See docs/source-audit.md.
.subckt port_at_0702 ib1 ib2 vdd vin1 vout1 vss
R1 vdd vout1 10k
R2 vin1 vout1 10k
R3 vin1 vss 10k
${prefix}4 vout1 ib2 vss vss ${nmos} ${width}
${prefix}5 ib2 ib1 vss vss ${nmos} ${mir}
${prefix}6 ib1 vin1 vss vss ${nmos} ${mir}
C7 vout1 vss 1p
.ends port_at_0702
