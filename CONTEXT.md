# Prefect Worker Images

This context describes the Docker images managed for Prefect work pools.

## Language

**Work Pool**:
A Prefect execution grouping that controls where matching flow runs are picked up and executed.
_Avoid_: Pool

**Process Work Pool**:
The existing Work Pool named `process-pool`, used to run Wrapper Flows that can start Role Image containers.
_Avoid_: process pool

**Worker Image**:
A Docker image managed by this repository that runs a Prefect Worker for the Process Work Pool.
_Avoid_: Pool Image

**Worker Image Repository**:
The Docker Hub repository `mizucopo/prefect-worker`, used as the shared publishing location for Worker Images managed by this repository.
_Avoid_: image destination, registry

**Upstream Prefect Image Tag**:
The full Prefect-provided Docker image tag used as the parent of the Worker Image, including its Python variant.
_Avoid_: version

**Worker Image Tag**:
A fixed Docker tag made from the Upstream Prefect Image Tag and, when assigned, an automatic Worker Image Revision. The moving `latest` alias points to the latest verified stable publication.
_Avoid_: version tag, custom tag

**Initial Worker Image Tag**:
The Worker Image Tag for the first publication of an Upstream Prefect Image Tag, provided the tag is available.
_Avoid_: latest, unversioned tag

**Worker Image Revision**:
The automatically assigned `rN` suffix for a new publication under the same Upstream Prefect Image Tag or when the initial tag is already occupied.
_Avoid_: patch version, Prefect version

**Worker Image Release**:
The publication of one Worker Image for a given Upstream Prefect Image Tag and its assigned Worker Image Revision.
_Avoid_: Docker release, version release

**Worker Image Release Tag**:
A Git tag that marks the numbered commit for a Worker Image Release and matches its Worker Image Tag.

**Role Image**:
A Docker image managed outside this repository that contains an existing containerized batch workload to be scheduled by Prefect. It does not contain Prefect flow definitions or depend on Prefect.
_Avoid_: Pool Image, Worker Image, batch image

**Deployment**:
A Prefect scheduleable unit that assigns a flow run to a Work Pool and provides runtime job variables such as the Role Image to execute.
_Avoid_: job, schedule

**Wrapper Flow**:
A thin Prefect flow that schedules a Prefect-unaware Role Image by starting it as a Docker container.
_Avoid_: Role Image, Docker Worker

**Host Docker Daemon**:
The Docker daemon on the host machine, accessed by the Worker Image through a mounted Docker socket. The Worker Image provides Docker CLI access but does not run Docker-in-Docker.
_Avoid_: Docker-in-Docker, container daemon

**Worker**:
A Prefect process that monitors a Work Pool and submits flow runs to the configured execution backend.
_Avoid_: Worker Image
