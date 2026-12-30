* Analog Circuits SKY130, analogtobi_0238. See docs/source-audit.md.
* Provide an input return so the common-gate stage has DC headroom.
.subckt port_return vb1 vdd vin1 vout1 vss
${prefix}1 vdd n5 vout1 vss ${nmos} ${width}
${prefix}2 n5 vb1 vin1 vss ${nmos} ${mir}
R3 vss vout1 10k
R4 n5 vdd 10k
Rreturn vin1 vss 20k
.ends port_return
