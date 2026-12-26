* Adapted from Analog Circuits SKY130. analogtobi_0955, core. See docs/blocks.md.
.subckt blk_at_0955 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 vout1 ib2 vdd vdd ${pmos} ${mir}
${prefix}2 ib2 ib2 vdd vdd ${pmos} ${mir}
${prefix}3 ib1 ib1 vss vss ${nmos} ${width}
${prefix}4 n6 vin1 vss vss ${nmos} ${width}
${prefix}5 vout1 ib1 n6 vss ${nmos} ${width}
.ends blk_at_0955
