#!/usr/bin/env fish

if ! test -n "$DB_IP"
    echo 'The DB_IP variable must be set'
    exit 1
end

if ! test -n "$DB_PORT"
    echo 'The DB_PORT variable must be set'
    exit 1
end

set ssh_timeout 5

function ssh
    command ssh -o "StrictHostKeyChecking=accept-new" \
        -o "ConnectTimeout=$ssh_timeout" \
        $argv
end

function container_stats
    set host $argv[1]
    set container $argv[2]
    set cons (
        ssh $host \
            "cat /proc/\$(podman inspect $container -f \"{{.State.Pid}}\")/net/tcp* | tail -n +2 | grep -v \" 0A \" | wc -l"
    )
    set smaps "$(
        ssh $host \
            "cat /proc/\$(podman inspect $container -f \"{{.State.Pid}}\")/smaps_rollup"
    )"

    if [ "$cons" = "" ]
        echo 'failed to retrieve connection count'
        return
    end

    if [ "$smaps" = "" ]
        echo 'failed to retrieve memory usage'
        return
    end

    set rss_kb (echo $smaps | grep -P -o '^Rss:\s+\K(\d+)')
    set pss_kb (echo $smaps | grep -P -o '^Pss:\s+\K(\d+)')
    set rss_b (math "$rss_kb * 1024")
    set pss_b (math "$pss_kb * 1024")

    echo "podman_connections,host=$host,container=$container sum=$cons
podman_memory_usage,host=$host,container=$container rss=$rss_b,pss=$pss_b" \
        | ncat --udp --send-only $DB_IP $DB_PORT
end

while true
    for host_container in $argv
        echo "checking $host_container"
        set pair (string split ':' $host_container)
        container_stats $pair
    end

    # Sleep randomly so we don't miss repeating outliers.
    sleep (random 60 300)
end
