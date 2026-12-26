* Adapted from Analog Circuits SKY130. analogtobi_0303, core. See docs/blocks.md.
.subckt blk_at_0303 ib1 ib2 vb1 vdd vin1 vout1 vss
${prefix}1 ib2 vb1 ib1 vss ${nmos} ${width}
${prefix}2 n7 vin1 vss vss ${nmos} ${width}
${prefix}3 vout1 ib2 n7 vss ${nmos} ${width}
R4 vdd vout1 10k
${prefix}5 ib1 n7 vdd vdd ${pmos} ${mir}
.ends blk_at_0303
