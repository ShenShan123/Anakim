* Adapted from Analog Circuits SKY130. analogtobi_0770, core. See docs/blocks.md.
.subckt blk_at_0770 ib1 ib2 ib3 ib4 iout2 vcont1 vdd vin1 vin2 vout1 vss
${prefix}1 iout2 ib4 vss vss ${nmos} ${width}
${prefix}2 ib2 ib4 vss vss ${nmos} ${width}
${prefix}3 vout1 ib3 vss vss ${nmos} ${width}
${prefix}4 ib1 ib3 vss vss ${nmos} ${width}
${prefix}5 ib4 vin2 ib2 vdd ${pmos} ${mir}
${prefix}6 ib2 vcont1 ib1 vdd ${pmos} ${mir}
${prefix}7 ib3 vin1 ib1 vdd ${pmos} ${mir}
.ends blk_at_0770
