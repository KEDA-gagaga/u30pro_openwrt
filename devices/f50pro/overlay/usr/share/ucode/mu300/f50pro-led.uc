// MU3356 physical outputs. White is a separate PMIC emitter, never GPIO green.
// Require the match to cover the input: newer ucode may treat ^/$ as line anchors.
function whole(s, re) { let m = match(s, re); return m && m[0] === '' + s ? m : null; }

const palette=['red','green','blue','white','off','yellow','cyan','purple'];
function colour(value,fallback) {return value in palette?value:fallback;}
export function colours(registered,nr,band,settings) {
    settings??={};
    return {
        net:registered?colour(settings[nr?'signal_5g':'signal_4g'],nr?'white':'blue'):
                       colour(settings.signal_offline,'red'),
        wifi:band=='5g'?colour(settings.wifi_5g,'white'):
             band=='2g'?colour(settings.wifi_2g,'green'):'off'
    };
};
export function channels(bank) {
    return [bank+'_red',bank+'_green',bank+'_blue',bank=='wifi'?'sc27xx:red':'sc27xx:green'];
};
export function output(bank,value,brightness,enabled) {
    let number=whole(''+brightness,/^\d+$/)?int(brightness):null;
    let level=number!=null && number>=0 && number<=255?number:(bank=='wifi'?127:255);
    let c=enabled=='0' || level==0?'off':colour(value,'off');
    let selected=[
        c=='red'   || c=='yellow' || c=='purple',
        c=='green' || c=='yellow' || c=='cyan',
        c=='blue'  || c=='cyan'   || c=='purple',
        c=='white'
    ];
    let values=[];
    for(let n,node in channels(bank))
        push(values,{node,brightness:selected[n]?(n==3?level:1):0});
    return values;
};
export function boot_colours(step) {
    let sequence=['red','green','blue','white'];
    return {net:sequence[step%4],wifi:sequence[(step+2)%4]};
};
