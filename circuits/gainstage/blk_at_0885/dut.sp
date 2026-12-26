* Adapted from Analog Circuits SKY130. analogtobi_0885, core. See docs/blocks.md.
.subckt blk_at_0885 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}3 ib1 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n7 vss vss ${nmos} ${width}
${prefix}5 n7 n9 vss vss ${nmos} ${width}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
${prefix}7 n6 vin2 n7 vdd ${nmos} ${width}
${prefix}8 n6 vin1 n9 vdd ${nmos} ${width}
C9 vout1 n7 1p
.ends blk_at_0885
