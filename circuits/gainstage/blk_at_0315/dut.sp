* Adapted from Analog Circuits SKY130. analogtobi_0315, core. See docs/blocks.md.
.subckt blk_at_0315 ib1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 n8 vss ${nmos} ${width}
${prefix}2 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}3 n7 vout1 vss vss ${nmos} ${width}
${prefix}4 n8 vout2 vss vss ${nmos} ${width}
${prefix}5 vout2 ib1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}7 ib1 ib1 vdd vdd ${pmos} ${mir}
.ends blk_at_0315
