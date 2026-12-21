-- Description: Read tx history of transparent zcash addresses
-- Version: 0.2.0
-- License: GPL-3.0
-- Source: cryptoaddrs:zec

function run(arg)
    -- api.zcha.in is offline, use the keyless ZecBlock API instead
    -- https://zecblock.com/docs
    local url = 'https://api.zecblock.com/v1/addresses/' .. arg['value']

    local session = http_mksession()
    local req = http_request(session, 'GET', url, {})
    local r = http_fetch_json(req)
    if last_err() then return end

    r = r['data']
    if not r then return end

    -- amounts are zatoshi decimal strings, timestamps are unix seconds
    local update = {
        balance=intval(tonumber(r['balanceZat'])),
        received=intval(tonumber(r['totalReceivedZat'])),
    }

    if r['firstSeen'] then
        update['first_seen'] = sn0int_time_from(tonumber(r['firstSeen']))
    end
    if r['lastSeen'] then
        update['last_withdrawal'] = sn0int_time_from(tonumber(r['lastSeen']))
    end

    db_update('cryptoaddr', arg, update)
end
